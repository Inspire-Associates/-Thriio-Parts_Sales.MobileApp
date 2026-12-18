import { Type } from 'class-transformer';
import { IsNotEmpty, ValidateNested } from 'class-validator';
import { AddressDto } from '../../auth/dto/register-workshop.dto.js';

/** A personal account's saved addresses, both replaced together. */
export class UpdateAddressesDto {
  @ValidateNested()
  @IsNotEmpty()
  @Type(() => AddressDto)
  deliveryAddress: AddressDto;

  @ValidateNested()
  @IsNotEmpty()
  @Type(() => AddressDto)
  billingAddress: AddressDto;
}
