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
import {
  PHONE_PATTERN,
  phoneValue,
  STREET_NUMBER_PATTERN,
  trimValue,
  VAT_PATTERN,
  vatValue,
} from '../../common/validation.js';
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
  /** House number, asked before the street. */
  @Transform(trimValue)
  @IsString()
  @Matches(STREET_NUMBER_PATTERN)
  streetNumber: string;

  /** The street, without the house number. */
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

  @Transform(vatValue)
  @IsString()
  @Matches(VAT_PATTERN)
  vatNumber: string;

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

  /**
   * From PUT /auth/register/workshop/authorized-id: the authorized
   * person's ID, required.
   */
  @IsString()
  @IsNotEmpty()
  @MaxLength(4096)
  authorizedIdToken: string;
}
