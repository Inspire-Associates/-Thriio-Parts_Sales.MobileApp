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

/**
 * Every field is optional: only what is sent is changed. The SIRET /
 * company number and the VAT number are set at registration and can't
 * change: sending them is refused (unknown fields are rejected).
 */
export class UpdateWorkshopDto {
  @Present()
  @Transform(trim)
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  workshopName?: string;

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
