import { HttpStatus, Injectable } from '@nestjs/common';
import { apiError } from '../common/api-error.js';
import { Prisma, type User } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import type {
  AddressDto,
  RegisterWorkshopDto,
} from '../auth/dto/register-workshop.dto.js';
import type { UpdateWorkshopDto } from './dto/update-workshop.dto.js';
import type { VerifiedSocialIdentity } from '../auth/google.service.js';
import type { OnboardingIdentity } from '../auth/token.service.js';

export interface PublicUser {
  id: string;
  email: string;
  fullName: string;
  role: User['role'];
}

export function toPublicUser(user: User): PublicUser {
  return {
    id: user.id,
    email: user.email,
    fullName: user.fullName,
    role: user.role,
  };
}

/** Stored as JSON on the workshop profile. */
function toAddressJson(address: AddressDto) {
  return {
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
  findAccount(id: string) {
    return this.prisma.user.findUnique({
      where: { id },
      select: {
        email: true,
        fullName: true,
        phone: true,
        role: true,
        workshop: {
          select: {
            workshopName: true,
            companyNumber: true,
            vatNumber: true,
            country: true,
            billingAddress: true,
            deliveryAddress: true,
          },
        },
      },
    });
  }

  updateProfile(id: string, data: { fullName: string; phone?: string | null }) {
    return this.prisma.user.update({
      where: { id },
      data: { fullName: data.fullName, phone: data.phone?.trim() || null },
    });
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

    const { country } = current;
    let companyNumber: string | undefined;

    if (dto.companyNumber !== undefined) {
      companyNumber = normalizeCompanyNumber(dto.companyNumber);

      const valid =
        country === 'FR' ? /^\d{14}$/.test(companyNumber) : !!companyNumber;
      if (!valid) {
        throw apiError(
          HttpStatus.BAD_REQUEST,
          'VALIDATION_FAILED',
          'The company number is invalid',
        );
      }

      if (
        companyNumber !== current.companyNumber &&
        (await this.companyNumberTaken(country, companyNumber))
      ) {
        throw companyNumberAlreadyUsed();
      }
    }

    try {
      await this.prisma.workshopProfile.update({
        where: { userId },
        data: {
          workshopName: dto.workshopName,
          companyNumber,
          vatNumber:
            dto.vatNumber === undefined
              ? undefined
              : dto.vatNumber.replace(/\s/g, '').toUpperCase() || null,
          billingAddress:
            dto.billingAddress && toAddressJson(dto.billingAddress),
          deliveryAddress:
            dto.deliveryAddress && toAddressJson(dto.deliveryAddress),
        },
      });
    } catch (error) {
      // Another workshop took the number between the check and the update.
      if (
        error instanceof Prisma.PrismaClientKnownRequestError &&
        error.code === 'P2002'
      ) {
        throw companyNumberAlreadyUsed();
      }
      throw error;
    }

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
              vatNumber:
                dto.vatNumber?.replace(/\s/g, '').toUpperCase() || null,
              country,
              billingAddress: toAddressJson(dto.billingAddress),
              deliveryAddress: toAddressJson(dto.deliveryAddress),
              acceptedTermsAt: new Date(),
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
