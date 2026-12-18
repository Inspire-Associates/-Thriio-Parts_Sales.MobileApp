import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createHash } from 'node:crypto';
import type { Redis } from 'ioredis';
import { apiError } from '../common/api-error.js';
import { REDIS } from '../redis/redis.module.js';

/** One suggestion while typing an address. */
export interface AddressSuggestion {
  /** "12 Rue de la Paix, 75002 Paris" */
  label: string;
  /** Empty when the result is a whole street. */
  streetNumber: string;
  street: string;
  postalCode: string;
  city: string;
  country: string;
}

export const GEO_COUNTRIES = ['FR', 'BE', 'LU', 'CH', 'MC'] as const;export type GeoCountry = (typeof GEO_COUNTRIES)[number];

const CACHE_SECONDS = 24 * 3600;
const TIMEOUT_MS = 4000;

interface Feature {
  properties: Record<string, unknown>;
}

const text = (value: unknown) => (typeof value === 'string' ? value : '');

/**
 * Address search-as-you-type.
 *
 * France: the national address base (Géoplateforme, free, no key).
 * Belgium, Luxembourg, Switzerland and Monaco: Photon (OpenStreetMap).
 * The public Photon server is for light use: set GEO_PHOTON_URL to your
 * own instance in production. Results are cached in Redis for a day.
 */
@Injectable()
export class GeoService {
  private readonly logger = new Logger(GeoService.name);
  private readonly franceUrl: string;
  private readonly photonUrl: string;

  constructor(
    config: ConfigService,
    @Inject(REDIS) private readonly redis: Redis,
  ) {
    this.franceUrl =
      config.get<string>('GEO_FRANCE_URL') ??
      'https://data.geopf.fr/geocodage/search';
    this.photonUrl =
      config.get<string>('GEO_PHOTON_URL') ?? 'https://photon.komoot.io/api/';
  }

  async search(
    query: string,
    country: GeoCountry,
    limit: number,
  ): Promise<AddressSuggestion[]> {
    // Suggestions start from the first character, letter, digit or symbol.
    const q = query.trim().replace(/\s+/g, ' ');
    if (!q) return [];

    const cacheKey = `geo:${country}:${limit}:${createHash('sha1')
      .update(q.toLowerCase())
      .digest('hex')}`;
    const cached = await this.redis.get(cacheKey);
    if (cached) return JSON.parse(cached) as AddressSuggestion[];

    let results: AddressSuggestion[];
    try {
      results =
        country === 'FR'
          ? await this.searchFranceOrShort(q, limit)
          : await this.searchPhoton(q, country, limit);
    } catch (error) {
      this.logger.warn(`Address search failed: ${String(error)}`);
      throw apiError(
        HttpStatus.SERVICE_UNAVAILABLE,
        'GEO_UNAVAILABLE',
        'Address search is not available right now',
      );
    }

    await this.redis.set(
      cacheKey,
      JSON.stringify(results),
      'EX',
      CACHE_SECONDS,
    );
    return results;
  }

  /**
   * The French base only takes 3+ characters starting with a letter or a
   * digit: shorter input, or input that is only symbols, goes to Photon
   * (France only), so a suggestion shows from the first key.
   */
  private async searchFranceOrShort(q: string, limit: number) {
    const clean = q.replace(/^[^\p{L}\p{N}]+/u, '');
    if (clean.length >= 3) {
      const results = await this.searchFrance(clean, limit);
      if (results.length) return results;
    }
    return this.searchPhoton(q, 'FR', limit);
  }

  private async searchFrance(q: string, limit: number) {
    const url = new URL(this.franceUrl);
    url.search = new URLSearchParams({
      q,
      autocomplete: '1',
      index: 'address',
      limit: String(limit),
    }).toString();

    const features = await this.fetchFeatures(url);
    return features
      .map(({ properties: p }) => {
        const street = text(p.street) || text(p.name);
        return {
          streetNumber: text(p.housenumber),
          street,
          postalCode: text(p.postcode),
          city: text(p.city),
          country: 'FR',
        };
      })
      .filter((s) => s.street && s.postalCode && s.city)
      .map(withLabel);
  }

  private async searchPhoton(q: string, country: GeoCountry, limit: number) {
    const url = new URL(this.photonUrl);
    const params = new URLSearchParams({
      q,
      limit: String(limit * 2),
      lang: country === 'CH' ? 'de' : 'fr',
      countrycode: country,
    });
    params.append('layer', 'house');
    params.append('layer', 'street');
    url.search = params.toString();

    const features = await this.fetchFeatures(url);
    const seen = new Set<string>();
    return features
      .map(({ properties: p }) => ({
        streetNumber: text(p.housenumber),
        street:
          text(p.street) || (text(p.type) === 'street' ? text(p.name) : ''),
        postalCode: text(p.postcode),
        city: text(p.city) || text(p.locality) || text(p.county),
        country: text(p.countrycode).toUpperCase(),
      }))
      .filter(
        (s) => s.country === country && s.street && s.postalCode && s.city,
      )
      .map(withLabel)
      .filter((s) => !seen.has(s.label) && !!seen.add(s.label))
      .slice(0, limit);
  }

  private async fetchFeatures(url: URL): Promise<Feature[]> {
    const response = await fetch(url, {
      headers: { 'User-Agent': 'thriio-backend', Accept: 'application/json' },
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    const body = (await response.json()) as { features?: Feature[] };
    return body.features ?? [];
  }
}

function withLabel(s: Omit<AddressSuggestion, 'label'>): AddressSuggestion {
  const street = [s.streetNumber, s.street].filter(Boolean).join(' ');
  return { ...s, label: `${street}, ${s.postalCode} ${s.city}` };
}
