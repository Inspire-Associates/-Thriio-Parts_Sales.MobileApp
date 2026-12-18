import { Transform, Type } from 'class-transformer';
import {
  Equals,
  IsBoolean,
  IsEmail,
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  ValidateNested,
} from 'class-validator';
import { PHONE_PATTERN, phoneValue } from '../../common/validation.js';
import { normalizeEmail } from './email.dto.js';
import { AddressDto } from './register-workshop.dto.js';

/**
 * A personal buyer, created at checkout: the email (proved by the code),
 * the name to deliver to and the delivery / billing addresses.
 */
export class RegisterPersonalDto {
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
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
  @IsNotEmpty()
  @Type(() => AddressDto)
  deliveryAddress: AddressDto;

  /** Left out when it is the same as the delivery address. */
  @IsOptional()
  @ValidateNested()
  @Type(() => AddressDto)
  billingAddress?: AddressDto | null;

  @IsBoolean()
  @Equals(true)
  acceptedTerms: boolean;

  /** Onboarding token from the email code or from Google. */
  @IsString()
  @IsNotEmpty()
  @MaxLength(4096)
  verificationToken: string;
}
