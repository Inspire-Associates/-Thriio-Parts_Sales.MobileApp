import { Transform } from 'class-transformer';
import { IsEmail, IsIn, IsOptional, Matches, MaxLength } from 'class-validator';

const normalizeEmail = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim().toLowerCase() : value;

export class RequestCodeDto {
  @Transform(normalizeEmail)
  @IsEmail()
  @MaxLength(254)
  email: string;

  /**
   * login: only for a registered email. registration: only for a new one.
   * checkout: either; a new email registers, a known one logs in.
   */
  @IsIn(['login', 'registration', 'checkout'])
  purpose: 'login' | 'registration' | 'checkout';

  @IsOptional()
  @IsIn(['fr', 'en'])
  locale?: 'fr' | 'en';
}

export class VerifyCodeDto {
  @Transform(normalizeEmail)
  @IsEmail()
  @MaxLength(254)
  email: string;

  @Matches(/^\d{4}$/)
  code: string;
}

export { normalizeEmail };
