import { describe, expect, it } from 'vitest';
import { canApprove, missingChecks } from './verification';
import type { Seller } from './seller';

const base: Seller = {
  id: '1',
  legalName: 'Garage A',
  registrationNo: '123',
  status: 'pending',
  createdAt: '2026-01-01T00:00:00Z',
  lifetimeSales: { cents: 0, currency: 'EUR' },
  checks: { identity: true, bank: true, registration: true, address: true },
};

describe('canApprove', () => {
  it('allows a pending seller with all checks', () => expect(canApprove(base)).toBe(true));
  it('blocks when a check is missing', () => {
    const s = { ...base, checks: { ...base.checks, bank: false } };
    expect(canApprove(s)).toBe(false);
    expect(missingChecks(s)).toEqual(['bank']);
  });
  it('blocks a suspended seller', () => expect(canApprove({ ...base, status: 'suspended' })).toBe(false));
});
