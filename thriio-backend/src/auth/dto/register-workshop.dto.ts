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
  Validate,
  ValidateNested,
  ValidatorConstraint,
  type ValidationArguments,
  type ValidatorConstraintInterface,
} from 'class-validator';
import { normalizeEmail } from './email.dto.js';

/** Same rules as the app's SupportedCountry. */
const POSTAL_PATTERNS: Record<string, RegExp> = {
  FR: /^\d{5}$/,
  BE: /^\d{4}$/,
  LU: /^(L-?)?\d{4}$/i,
  CH: /^\d{4}$/,
  MC: /^980\d{2}$/,
};

@ValidatorConstraint({ name: 'postalCodeForCountry' })
class PostalCodeForCountry implements ValidatorConstraintInterface {
  validate(value: unknown, args: ValidationArguments) {
    const country = (args.object as AddressDto).country;
    const pattern = POSTAL_PATTERNS[country];
    return typeof value === 'string' && !!pattern && pattern.test(value.trim());
  }

  defaultMessage() {
    return 'postalCode does not match the country';
  }
}

export class AddressDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(200)
  line1: string;

  @IsOptional()
  @IsString()
  @MaxLength(200)
  line2?: string | null;

  @IsString()
  @Validate(PostalCodeForCountry)
  postalCode: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(120)
  city: string;

  @IsIn(Object.keys(POSTAL_PATTERNS))
  country: string;
}

export class RegisterWorkshopDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  workshopName: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(40)
  companyNumber: string;

  @IsOptional()
  @IsString()
  @MaxLength(20)
  vatNumber?: string | null;

  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  fullName: string;

  @Transform(normalizeEmail)
  @IsEmail()
  email: string;

  @IsOptional()
  @Matches(/^\+?[\d\s().-]{8,20}$/)
  phone?: string | null;

  @ValidateNested()
  @Type(() => AddressDto)
  billingAddress: AddressDto;

  @ValidateNested()
  @Type(() => AddressDto)
  deliveryAddress: AddressDto;

  @IsBoolean()
  @Equals(true)
  acceptedTerms: boolean;

  /** Onboarding token from the email code, or a Google ID token. */
  @IsString()
  @IsNotEmpty()
  @MaxLength(4096)
  verificationToken: string;
}
