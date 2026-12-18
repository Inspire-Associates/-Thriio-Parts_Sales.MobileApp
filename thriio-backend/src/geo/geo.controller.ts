import { Controller, Get, Query } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { Type } from 'class-transformer';
import {
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';
import { GEO_COUNTRIES, GeoService, type GeoCountry } from './geo.service.js';

export class AddressSearchQuery {
  @IsString()
  @MaxLength(200)
  q: string;

  @IsIn(GEO_COUNTRIES)
  country: GeoCountry;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(10)
  limit?: number;
}

/** Public: guests type addresses at checkout too. */
@Controller('geo')
export class GeoController {
  constructor(private readonly geo: GeoService) {}

  /** GET /geo/addresses?q=12 rue de la paix&country=FR */
  @Get('addresses')
  // Searches start from the first key, so allow a fast typist.
  @Throttle({ default: { limit: 120, ttl: 60_000 } })
  addresses(@Query() query: AddressSearchQuery) {
    return this.geo.search(query.q, query.country, query.limit ?? 5);
  }
}
