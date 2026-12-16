import { Transform, Type } from 'class-transformer';
import {
  IsNotEmpty,
  IsString,
  MaxLength,
  ValidateIf,
  ValidateNested,
} from 'class-validator';
import { AddressDto } from '../../auth/dto/register-workshop.dto.js';

const trim = ({ value }: { value: unknown }) =>
  typeof value === 'string' ? value.trim() : value;

/** A field that may be left out, but not sent as null. */
const Present = () => ValidateIf((_, value) => value !== undefined);

/** Every field is optional: only what is sent is changed. */
export class UpdateWorkshopDto {
  @Present()
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  workshopName?: string;

  @Present()
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(40)
  companyNumber?: string;

  /** An empty string removes the VAT number. */
  @Present()
  @Transform(trim)
  @IsString()
  @MaxLength(20)
  vatNumber?: string;

  @Present()
  @ValidateNested()
  @IsNotEmpty()
  @Type(() => AddressDto)
  billingAddress?: AddressDto;

  @Present()
  @ValidateNested()
  @IsNotEmpty()
  @Type(() => AddressDto)
  deliveryAddress?: AddressDto;
}
