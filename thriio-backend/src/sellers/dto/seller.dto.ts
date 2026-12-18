import { Transform, Type } from 'class-transformer';
import {
  Equals,
  IsBoolean,
  IsEmail,
  IsIn,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  ValidateIf,
  ValidateNested,
} from 'class-validator';
import { normalizeEmail } from '../../auth/dto/email.dto.js';
import {
  PHONE_PATTERN,
  phoneValue,
  VAT_PATTERN,
  vatValue,
} from '../../common/validation.js';
import { AddressDto } from '../../auth/dto/register-workshop.dto.js';

export const BUSINESS_TYPES = [
  'PARTS_STORE',
  'GARAGE',
  'DISMANTLER',
  'OTHER',
] as const;

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** A field that may be left out, but not sent as null. */
const Present = () => ValidateIf((_, value) => value !== undefined);

/** Screen 1 (Business Details) of a new seller, after the email code. */
export class RegisterSellerDto {
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  businessName: string;

  @IsIn(BUSINESS_TYPES)
  businessType: (typeof BUSINESS_TYPES)[number];

  /** The contact person; becomes the account's name. */
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  fullName: string;

  @Transform(normalizeEmail)
  @IsEmail()
  email: string;

  @Transform(phoneValue)
  @IsString()
  @Matches(PHONE_PATTERN)
  phone: string;

  @ValidateNested()
  @Type(() => AddressDto)
  address: AddressDto;

  /** Onboarding token from the registration email code. */
  @IsString()
  @IsNotEmpty()
  @MaxLength(4096)
  verificationToken: string;
}

/** "Edit Details": only what is sent changes. Not while under review. */
export class UpdateSellerDto {
  @Present()
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  businessName?: string;

  @Present()
  @IsIn(BUSINESS_TYPES)
  businessType?: (typeof BUSINESS_TYPES)[number];

  @Present()
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  fullName?: string;

  /** Required for sellers: can be changed, not removed. */
  @Present()
  @Transform(phoneValue)
  @IsString()
  @Matches(PHONE_PATTERN)
  phone?: string;

  @Present()
  @ValidateNested()
  @Type(() => AddressDto)
  address?: AddressDto;
}

/** Screen 2 (Business Verification): "Submit for Verification". */
export class SubmitSellerDto {
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(40)
  registrationNumber: string;

  /** Kept for older app versions: every seller is VAT registered now. */
  @IsOptional()
  @IsBoolean()
  vatRegistered?: boolean;

  /** Required, in the format of a supported country (see VAT_PATTERN). */
  @Transform(vatValue)
  @IsString()
  @Matches(VAT_PATTERN)
  vatNumber: string;

  @IsBoolean()
  @Equals(true)
  acceptedTerms: boolean;
}
