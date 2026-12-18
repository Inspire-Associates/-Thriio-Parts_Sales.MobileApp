import {
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
} from 'class-validator';
import { Transform } from 'class-transformer';
import { PHONE_PATTERN, phoneValue } from '../../common/validation.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** What a user may change about themselves. The email is not editable. */
export class UpdateProfileDto {
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  fullName: string;

  /** Required by the service: every account keeps a number. */
  @IsOptional()
  @Transform(phoneValue)
  @Matches(PHONE_PATTERN)
  phone?: string | null;
}
