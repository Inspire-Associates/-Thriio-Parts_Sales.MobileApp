import { Transform } from 'class-transformer';
import {
  IsEmail,
  IsIn,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
  MinLength,
} from 'class-validator';
import { normalizeEmail } from './email.dto.js';

/**
 * The app's rules: 8+ characters with an uppercase letter, a lowercase
 * letter, a number and a special character.
 */
export const PASSWORD_PATTERN =
  /^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[^A-Za-z\d\s]).{8,128}$/;

class EmailOnly {
  @Transform(normalizeEmail)
  @IsEmail()
  @MaxLength(254)
  email: string;
}

/** Login step 1: "Continue" with the email. */
export class LoginStartDto extends EmailOnly {
  @IsOptional()
  @IsIn(['fr', 'en'])
  locale?: 'fr' | 'en';
}

export class PasswordLoginDto extends EmailOnly {
  /** Not checked against the rules: older passwords must still work. */
  @IsString()
  @MinLength(1)
  @MaxLength(128)
  password: string;
}

/** "Forgot password?": emails a reset code. */
export class ForgotPasswordDto extends LoginStartDto {}

/** Reset step 2: the emailed code -> reset token. */
export class VerifyResetCodeDto extends EmailOnly {
  @Matches(/^\d{4}$/)
  code: string;
}

/** Reset step 3: the token from step 2 + the new password. */
export class ResetPasswordDto {
  @IsString()
  @MinLength(1)
  @MaxLength(2048)
  resetToken: string;

  @IsString()
  @Matches(PASSWORD_PATTERN)
  newPassword: string;
}

/** Manage profile: create a password, or change it. */
export class SetPasswordDto {
  /** Needed only when the account already has a password. */
  @IsOptional()
  @IsString()
  @MaxLength(128)
  currentPassword?: string;

  @IsString()
  @Matches(PASSWORD_PATTERN)
  newPassword: string;
}
