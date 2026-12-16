import {
  IsNotEmpty,
  IsOptional,
  IsString,
  Matches,
  MaxLength,
} from 'class-validator';
import { Transform } from 'class-transformer';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** What a user may change about themselves. The email is not editable. */
export class UpdateProfileDto {
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  fullName: string;

  /** Null or left out clears the number. */
  @IsOptional()
  @Matches(/^\+?[\d\s().-]{8,20}$/)
  phone?: string | null;
}
