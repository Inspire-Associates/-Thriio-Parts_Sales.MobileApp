import { InjectQueue } from '@nestjs/bullmq';
import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import type { Queue } from 'bullmq';
import { randomUUID } from 'node:crypto';
import {
  checkDocumentFile,
  cleanDocumentFileName,
} from '../media/document-file.js';
import type { AddressDto } from '../auth/dto/register-workshop.dto.js';
import type { OnboardingIdentity } from '../auth/token.service.js';
import { apiError } from '../common/api-error.js';
import { normalizeVat } from '../common/validation.js';
import {
  Prisma,
  type SellerDocumentType,
  type SellerStatus,
} from '../generated/prisma/client.js';
import {
  MEDIA_CLEANUP_QUEUE,
  type DeleteObjectJob,
} from '../media/media.types.js';
import { StorageService } from '../media/storage.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import type {
  RegisterSellerDto,
  SubmitSellerDto,
  UpdateSellerDto,
} from './dto/seller.dto.js';

export const DOCUMENT_TYPES: SellerDocumentType[] = [
  'BUSINESS_REGISTRATION',
  'TAX_CERTIFICATE',
  'REPRESENTATIVE_ID',
];

/** In the URL: /sellers/me/documents/business-registration */
export const DOCUMENT_SLUGS: Record<string, SellerDocumentType> = {
  'business-registration': 'BUSINESS_REGISTRATION',
  'tax-certificate': 'TAX_CERTIFICATE',
  'representative-id': 'REPRESENTATIVE_ID',
};

const LINK_TTL_SECONDS = 5 * 60;

/** Business details and documents can change only before review. */
const EDITABLE: SellerStatus[] = ['DRAFT', 'REJECTED'];

function toAddressJson(address: AddressDto) {
  return {
    streetNumber: address.streetNumber.trim(),
    line1: address.line1.trim(),
    line2: address.line2?.trim() || null,
    postalCode: address.postalCode.trim().toUpperCase(),
    city: address.city.trim(),
    country: address.country,
  };
}

function notASeller() {
  return apiError(HttpStatus.NOT_FOUND, 'NOT_FOUND', 'Not a seller account');
}

function locked() {
  return apiError(
    HttpStatus.CONFLICT,
    'APPLICATION_LOCKED',
    'The application is being reviewed and can no longer be changed',
  );
}

/**
 * Seller registration and verification. Documents go to private S3
 * storage (never the public /media route); PostgreSQL keeps their keys and
 * statuses; replaced files are deleted by the BullMQ cleanup job.
 */
@Injectable()
export class SellersService {
  private readonly logger = new Logger(SellersService.name);
  private readonly linkSecret: string;

  constructor(
    private readonly prisma: PrismaService,
    private readonly storage: StorageService,
    private readonly jwt: JwtService,
    @InjectQueue(MEDIA_CLEANUP_QUEUE)
    private readonly cleanup: Queue<DeleteObjectJob>,
    config: ConfigService,
  ) {
    this.linkSecret = config.getOrThrow<string>('JWT_ACCESS_SECRET');
  }

  /** Creates the seller account (status DRAFT). */
  async create(
    email: string,
    dto: RegisterSellerDto,
    identity?: OnboardingIdentity,
  ) {
    try {
      return await this.prisma.user.create({
        data: {
          email,
          fullName: dto.fullName,
          phone: dto.phone,
          role: 'SELLER',
          seller: {
            create: {
              businessName: dto.businessName,
              businessType: dto.businessType,
              country: dto.address.country,
              address: toAddressJson(dto.address),
            },
          },
          identities: identity
            ? {
                create: {
                  provider: identity.provider,
                  subject: identity.subject,
                },
              }
            : undefined,
        },
      });
    } catch (error) {
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        throw apiError(
          HttpStatus.CONFLICT,
          'EMAIL_ALREADY_USED',
          'This email already has a Thriio account',
        );
      }
      throw error;
    }
  }

  /** Everything the three seller screens show. */
  async application(userId: string) {
    const seller = await this.prisma.sellerProfile.findUnique({
      where: { userId },
      include: {
        user: { select: { email: true, fullName: true, phone: true } },
        documents: true,
      },
    });
    if (!seller) throw notASeller();

    const year = seller.createdAt.getUTCFullYear();

    return {
      applicationId: `SEL-${year}-${String(seller.applicationNumber).padStart(5, '0')}`,
      status: seller.status,
      businessName: seller.businessName,
      businessType: seller.businessType,
      contactName: seller.user.fullName,
      email: seller.user.email,
      phone: seller.user.phone,
      country: seller.country,
      address: seller.address,
      registrationNumber: seller.registrationNumber,
      vatRegistered: seller.vatRegistered,
      vatNumber: seller.vatNumber,
      submittedAt: seller.submittedAt,
      reviewStartedAt: seller.reviewStartedAt,
      verifiedAt: seller.verifiedAt,
      documents: seller.documents.map((document) => ({
        type: document.type,
        fileName: document.fileName,
        contentType: document.contentType,
        size: document.size,
        status: document.status,
        uploadedAt: document.uploadedAt,
      })),
    };
  }

  async update(userId: string, dto: UpdateSellerDto) {
    await this.editable(userId);

    await this.prisma.user.update({
      where: { id: userId },
      data: {
        fullName: dto.fullName,
        phone: dto.phone,
        seller: {
          update: {
            businessName: dto.businessName,
            businessType: dto.businessType,
            country: dto.address?.country,
            address: dto.address && toAddressJson(dto.address),
          },
        },
      },
    });

    return this.application(userId);
  }

  async uploadDocument(
    userId: string,
    type: SellerDocumentType,
    file: { buffer: Buffer; originalname?: string },
  ) {
    await this.editable(userId);

    const { body, contentType, extension } = await checkDocumentFile(
      file.buffer,
    );
    const key = `seller-documents/${userId}/${randomUUID()}.${extension}`;
    await this.storage.put(key, body, contentType);

    const fileName = cleanDocumentFileName(file.originalname, extension);
    const data = { key, fileName, contentType, size: body.length };

    let previous: string | undefined;
    try {
      const existing = await this.prisma.sellerDocument.findUnique({
        where: { sellerId_type: { sellerId: userId, type } },
        select: { key: true },
      });
      previous = existing?.key;

      await this.prisma.sellerDocument.upsert({
        where: { sellerId_type: { sellerId: userId, type } },
        create: { sellerId: userId, type, ...data },
        update: { ...data, status: 'PENDING', uploadedAt: new Date() },
      });
    } catch (error) {
      await this.scheduleDelete(key);
      throw error;
    }

    if (previous) await this.scheduleDelete(previous);
    return this.application(userId);
  }

  async removeDocument(userId: string, type: SellerDocumentType) {
    await this.editable(userId);

    const existing = await this.prisma.sellerDocument.findUnique({
      where: { sellerId_type: { sellerId: userId, type } },
      select: { id: true, key: true },
    });
    if (!existing) return this.application(userId);

    await this.prisma.sellerDocument.delete({ where: { id: existing.id } });
    await this.scheduleDelete(existing.key);
    return this.application(userId);
  }

  /**
   * A link to the user's own document that works for 5 minutes without a
   * login header, so the phone's browser or image viewer can open it.
   */
  async documentLink(userId: string, type: SellerDocumentType) {
    const document = await this.prisma.sellerDocument.findUnique({
      where: { sellerId_type: { sellerId: userId, type } },
      select: { id: true },
    });
    if (!document) throw apiError(HttpStatus.NOT_FOUND, 'NOT_FOUND');

    const token = await this.jwt.signAsync(
      { sub: document.id, typ: 'seller-document' },
      { secret: this.linkSecret, expiresIn: LINK_TTL_SECONDS },
    );
    return { path: `/sellers/documents/file?token=${token}` };
  }

  async openDocument(token: string) {
    let id: string;
    try {
      const payload = await this.jwt.verifyAsync<{ sub: string; typ: string }>(
        token,
        { secret: this.linkSecret },
      );
      if (payload.typ !== 'seller-document') throw new Error('wrong type');
      id = payload.sub;
    } catch {
      throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    }

    const document = await this.prisma.sellerDocument.findUnique({
      where: { id },
    });
    const stream = document && (await this.storage.get(document.key));
    if (!document || !stream) throw apiError(HttpStatus.NOT_FOUND, 'NOT_FOUND');

    return { stream, document };
  }

  async submit(userId: string, dto: SubmitSellerDto) {
    const seller = await this.editable(userId);

    const uploaded = new Set(
      (
        await this.prisma.sellerDocument.findMany({
          where: { sellerId: userId },
          select: { type: true },
        })
      ).map((document) => document.type),
    );
    const missing = DOCUMENT_TYPES.filter((type) => !uploaded.has(type));
    if (missing.length > 0) {
      throw apiError(
        HttpStatus.BAD_REQUEST,
        'DOCUMENTS_MISSING',
        'Upload every required document first',
        { missing },
      );
    }

    const registrationNumber = dto.registrationNumber
      .replace(/[\s.-]/g, '')
      .toUpperCase();
    if (seller.country === 'FR' && !/^\d{14}$/.test(registrationNumber)) {
      throw apiError(
        HttpStatus.BAD_REQUEST,
        'VALIDATION_FAILED',
        'A SIRET has 14 digits',
        [{ field: 'registrationNumber', rules: ['siret'] }],
      );
    }

    await this.prisma.sellerProfile.update({
      where: { userId },
      data: {
        registrationNumber,
        vatRegistered: true,
        vatNumber: normalizeVat(dto.vatNumber),
        acceptedTermsAt: new Date(),
        status: 'SUBMITTED',
        submittedAt: new Date(),
        reviewStartedAt: null,
      },
    });

    return this.application(userId);
  }

  /** The seller profile, if it may still be changed. */
  private async editable(userId: string) {
    const seller = await this.prisma.sellerProfile.findUnique({
      where: { userId },
      select: { status: true, country: true },
    });
    if (!seller) throw notASeller();
    if (!EDITABLE.includes(seller.status)) throw locked();
    return seller;
  }

  private async scheduleDelete(key: string) {
    try {
      await this.cleanup.add(
        'delete',
        { key },
        {
          attempts: 5,
          backoff: { type: 'exponential', delay: 5_000 },
          removeOnComplete: true,
          removeOnFail: 1000,
        },
      );
    } catch (error) {
      this.logger.error(`Could not queue deletion of ${key}: ${String(error)}`);
    }
  }
}
