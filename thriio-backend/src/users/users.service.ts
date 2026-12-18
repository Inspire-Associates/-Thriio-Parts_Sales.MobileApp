import { HttpStatus, Injectable } from '@nestjs/common';
import { apiError } from '../common/api-error.js';
import { mediaUrl } from '../media/media-url.js';
import type { RegisterPersonalDto } from '../auth/dto/register-personal.dto.js';
import { Prisma, type User } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import type {
  AddressDto,
  RegisterWorkshopDto,
} from '../auth/dto/register-workshop.dto.js';
import type { UpdateAddressesDto } from './dto/update-addresses.dto.js';
import type { UpdateWorkshopDto } from './dto/update-workshop.dto.js';
import type { VerifiedSocialIdentity } from '../auth/google.service.js';
import type { OnboardingIdentity } from '../auth/token.service.js';
import {
  authorizedIdColumns,
  type StoredAuthorizedId,
} from '../workshops/authorized-id.js';

export interface PublicUser {
  id: string;
  email: string;
  fullName: string;
  role: User['role'];
  avatarUrl: string | null;
}

export function toPublicUser(user: User): PublicUser {
  return {
    id: user.id,
    email: user.email,
    fullName: user.fullName,
    role: user.role,
    avatarUrl: mediaUrl(user.avatarKey),
  };
}

/** Stored as JSON on the workshop profile, the user and orders. */
export function toAddressJson(address: AddressDto) {
  return {
    streetNumber: address.streetNumber.trim(),
    line1: address.line1.trim(),
    line2: address.line2?.trim() || null,
    postalCode: address.postalCode.trim().toUpperCase(),
    city: address.city.trim(),
    country: address.country,
  };
}

/** "732 829 320 00074" and "73282932000074" are the same number. */
function normalizeCompanyNumber(value: string) {
  return value.replace(/[\s.-]/g, '').toUpperCase();
}

function companyNumberAlreadyUsed() {
  return apiError(
    HttpStatus.CONFLICT,
    'COMPANY_NUMBER_ALREADY_USED',
    'A workshop with this company number is already registered',
  );
}

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  findById(id: string) {
    return this.prisma.user.findUnique({ where: { id } });
  }

  findByEmail(email: string) {
    return this.prisma.user.findUnique({ where: { email } });
  }

  /** The user with their workshop profile, limited to what the app shows. */
  async findAccount(id: string) {
    const account = await this.prisma.user.findUnique({
      where: { id },
      select: {
        email: true,
        fullName: true,
        phone: true,
        role: true,
        avatarKey: true,
        passwordHash: true,
        deliveryAddress: true,
        billingAddress: true,
        workshop: {
          select: {
            logoKey: true,
            workshopName: true,
            companyNumber: true,
            vatNumber: true,
            country: true,
            billingAddress: true,
            deliveryAddress: true,
            authorizedIdFileName: true,
            authorizedIdContentType: true,
            authorizedIdSize: true,
            authorizedIdStatus: true,
            authorizedIdUploadedAt: true,
          },
        },
      },
    });
    if (!account) return null;

    // Storage keys stay internal; the app gets URLs.
    const {
      avatarKey,
      passwordHash,
      workshop,
      deliveryAddress,
      billingAddress,
      ...base
    } = account;
    // The hash never leaves the server: only whether there is one.
    const rest = { ...base, hasPassword: passwordHash !== null };
    // A workshop's addresses live on its profile.
    const addresses = workshop
      ? {
          deliveryAddress: workshop.deliveryAddress,
          billingAddress: workshop.billingAddress,
        }
      : {
          deliveryAddress: deliveryAddress ?? null,
          billingAddress: billingAddress ?? deliveryAddress ?? null,
        };
    if (!workshop) {
      return {
        ...rest,
        ...addresses,
        avatarUrl: mediaUrl(avatarKey),
        workshop: null,
      };
    }

    const {
      logoKey,
      authorizedIdFileName,
      authorizedIdContentType,
      authorizedIdSize,
      authorizedIdStatus,
      authorizedIdUploadedAt,
      ...details
    } = workshop;
    // Null for workshops registered before the ID was asked.
    const authorizedId =
      authorizedIdFileName && authorizedIdContentType
        ? {
            fileName: authorizedIdFileName,
            contentType: authorizedIdContentType,
            size: authorizedIdSize ?? 0,
            status: authorizedIdStatus ?? 'PENDING',
            uploadedAt: authorizedIdUploadedAt,
          }
        : null;
    return {
      ...rest,
      ...addresses,
      avatarUrl: mediaUrl(avatarKey),
      workshop: { ...details, logoUrl: mediaUrl(logoKey), authorizedId },
    };
  }

  /** Creates a personal (non-workshop) buyer account. */
  async createPersonal(
    email: string,
    dto: RegisterPersonalDto,
    identity?: OnboardingIdentity,
  ) {
    try {
      return await this.prisma.user.create({
        data: {
          email,
          fullName: dto.fullName.trim(),
          phone: dto.phone?.trim() || null,
          role: 'CUSTOMER',
          acceptedTermsAt: new Date(),
          deliveryAddress: toAddressJson(dto.deliveryAddress),
          billingAddress: toAddressJson(
            dto.billingAddress ?? dto.deliveryAddress,
          ),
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

  /** Every account (buyer, workshop, seller) must keep a phone number. */
  async updateProfile(
    id: string,
    data: { fullName: string; phone?: string | null },
  ) {
    const user = await this.findById(id);
    if (!user) throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    if (!data.phone?.trim()) {
      throw apiError(
        HttpStatus.BAD_REQUEST,
        'VALIDATION_FAILED',
        'A phone number is required',
      );
    }

    return this.prisma.user.update({
      where: { id },
      data: { fullName: data.fullName, phone: data.phone?.trim() || null },
    });
  }

  /**
   * A personal account's saved addresses. Workshops change theirs with
   * updateWorkshop; sellers don't buy.
   */
  async updateAddresses(userId: string, dto: UpdateAddressesDto) {
    const user = await this.findById(userId);
    if (!user) throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    if (user.role !== 'CUSTOMER') {
      throw apiError(
        HttpStatus.FORBIDDEN,
        'FORBIDDEN',
        'Only personal accounts keep their addresses here',
      );
    }

    await this.prisma.user.update({
      where: { id: userId },
      data: {
        deliveryAddress: toAddressJson(dto.deliveryAddress),
        billingAddress: toAddressJson(dto.billingAddress),
      },
    });
    return this.findAccount(userId);
  }

  /** Updates the user's workshop and returns the refreshed account. */
  async updateWorkshop(userId: string, dto: UpdateWorkshopDto) {
    const current = await this.prisma.workshopProfile.findUnique({
      where: { userId },
    });
    if (!current) {
      throw apiError(
        HttpStatus.NOT_FOUND,
        'NOT_FOUND',
        'This account has no workshop',
      );
    }

    // The SIRET / company number and VAT number stay as registered.
    await this.prisma.workshopProfile.update({
      where: { userId },
      data: {
        workshopName: dto.workshopName,
        billingAddress: dto.billingAddress && toAddressJson(dto.billingAddress),
        deliveryAddress:
          dto.deliveryAddress && toAddressJson(dto.deliveryAddress),
      },
    });

    return this.findAccount(userId);
  }

  /**
   * Finds the user for a Google / Apple identity: by the provider ID, or
   * by the (verified) email, linking the identity on first use.
   */
  async findBySocialIdentity(identity: VerifiedSocialIdentity) {
    const linked = await this.prisma.authIdentity.findUnique({
      where: {
        provider_subject: {
          provider: identity.provider,
          subject: identity.subject,
        },
      },
      include: { user: true },
    });
    if (linked) return linked.user;

    const user = await this.findByEmail(identity.email);
    if (!user) return null;

    await this.prisma.authIdentity.create({
      data: {
        provider: identity.provider,
        subject: identity.subject,
        userId: user.id,
      },
    });

    return user;
  }

  /** Creates the user + workshop profile in one transaction. */
  async createWorkshop(
    email: string,
    dto: RegisterWorkshopDto,
    authorizedId: StoredAuthorizedId,
    identity?: OnboardingIdentity,
  ) {
    const country = dto.billingAddress.country;
    const companyNumber = normalizeCompanyNumber(dto.companyNumber);

    if (await this.companyNumberTaken(country, companyNumber)) {
      throw companyNumberAlreadyUsed();
    }

    try {
      return await this.prisma.user.create({
        data: {
          email,
          fullName: dto.fullName.trim(),
          phone: dto.phone?.trim() || null,
          role: 'WORKSHOP',
          workshop: {
            create: {
              workshopName: dto.workshopName.trim(),
              companyNumber,
              vatNumber: dto.vatNumber,
              country,
              billingAddress: toAddressJson(dto.billingAddress),
              deliveryAddress: toAddressJson(dto.deliveryAddress),
              acceptedTermsAt: new Date(),
              ...authorizedIdColumns(authorizedId),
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
        // Two registrations at the same moment: see which value collided.
        if (await this.companyNumberTaken(country, companyNumber)) {
          throw companyNumberAlreadyUsed();
        }
        throw apiError(
          HttpStatus.CONFLICT,
          'EMAIL_ALREADY_USED',
          'This email already has a Thriio account',
        );
      }
      throw error;
    }
  }

  private async companyNumberTaken(country: string, companyNumber: string) {
    const existing = await this.prisma.workshopProfile.findUnique({
      where: { country_companyNumber: { country, companyNumber } },
      select: { userId: true },
    });
    return existing !== null;
  }
}
