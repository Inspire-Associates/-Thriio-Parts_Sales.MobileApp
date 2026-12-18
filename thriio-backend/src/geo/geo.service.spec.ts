import { ConfigService } from '@nestjs/config';
import type { Redis } from 'ioredis';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { GeoService } from './geo.service.js';

const photonBody = {
  features: [
    {
      properties: {
        type: 'house',
        housenumber: '12',
        street: 'Rue de Rivoli',
        postcode: '75001',
        city: 'Paris',
        countrycode: 'FR',
      },
    },
  ],
};

const franceBody = {
  features: [
    {
      properties: {
        housenumber: '12',
        street: 'Rue de la Paix',
        postcode: '75002',
        city: 'Paris',
      },
    },
  ],
};

function setup(franceFeatures = franceBody) {
  const redis = { get: vi.fn().mockResolvedValue(null), set: vi.fn() };
  const fetchMock = vi.fn((url: URL) =>
    Promise.resolve(
      new Response(
        JSON.stringify(
          url.hostname === 'data.geopf.fr' ? franceFeatures : photonBody,
        ),
      ),
    ),
  );
  vi.stubGlobal('fetch', fetchMock);
  const geo = new GeoService(
    new ConfigService({}),
    redis as unknown as Redis,
  );
  const hosts = () =>
    fetchMock.mock.calls.map(([url]) => (url as URL).hostname);
  const queries = () =>
    fetchMock.mock.calls.map(([url]) => (url as URL).searchParams.get('q'));
  return { geo, hosts, queries };
}

afterEach(() => vi.unstubAllGlobals());

describe('GeoService.search', () => {
  it('suggests from a single character', async () => {
    const { geo, hosts } = setup();
    const results = await geo.search('r', 'FR', 5);

    expect(results.map((r) => r.label)).toEqual([
      '12 Rue de Rivoli, 75001 Paris',
    ]);
    // Too short for the French base: Photon, limited to France.
    expect(hosts()).toEqual(['photon.komoot.io']);
  });

  it('accepts symbols and digits', async () => {
    const { geo, hosts } = setup();
    expect(await geo.search('#', 'FR', 5)).toHaveLength(1);
    expect(await geo.search('12', 'BE', 5)).toEqual([]); // FR result filtered
    expect(hosts()).toEqual(['photon.komoot.io', 'photon.komoot.io']);
  });

  it('uses the French base from 3 characters, without leading symbols', async () => {
    const { geo, hosts, queries } = setup();
    const results = await geo.search('-rue de la', 'FR', 5);

    expect(results[0].street).toBe('Rue de la Paix');
    expect(hosts()).toEqual(['data.geopf.fr']);
    expect(queries()).toEqual(['rue de la']);
  });

  it('falls back to Photon when the French base finds nothing', async () => {
    const { geo, hosts } = setup({ features: [] });
    expect(await geo.search('xyz', 'FR', 5)).toHaveLength(1);
    expect(hosts()).toEqual(['data.geopf.fr', 'photon.komoot.io']);
  });

  it('returns nothing for blank input', async () => {
    const { geo, hosts } = setup();
    expect(await geo.search('   ', 'FR', 5)).toEqual([]);
    expect(hosts()).toEqual([]);
  });
});
