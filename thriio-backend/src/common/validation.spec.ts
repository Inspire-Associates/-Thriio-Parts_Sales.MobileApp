import { describe, expect, it } from 'vitest';
import { normalizePhone, PHONE_PATTERN } from './validation.js';

const valid = (raw: string) => PHONE_PATTERN.test(normalizePhone(raw));

describe('phone numbers', () => {
  it('normalizes to E.164, dropping the leading 0', () => {
    expect(normalizePhone('+33 6 12 34 56 78')).toBe('+33612345678');
    expect(normalizePhone('+33 (0)6 12 34 56 78')).toBe('+33612345678');
    expect(normalizePhone('0032 470.12.34.56')).toBe('+32470123456');
    expect(normalizePhone('+41 079 123 45 67')).toBe('+41791234567');
  });

  it('accepts each supported country with its own length', () => {
    expect(valid('+33612345678')).toBe(true);
    expect(valid('+32470123456')).toBe(true);
    expect(valid('+3221234567')).toBe(true); // Brussels landline
    expect(valid('+352621123456')).toBe(true);
    expect(valid('+41791234567')).toBe(true);
    expect(valid('+377612345678')).toBe(true);
    expect(valid('+37798123456')).toBe(true);
  });

  it('refuses wrong lengths, other countries and missing codes', () => {
    expect(valid('+3361234567')).toBe(false); // 8 digits for France
    expect(valid('+336123456789')).toBe(false);
    expect(valid('+4915112345678')).toBe(false); // Germany
    expect(valid('0612345678')).toBe(false); // no calling code
    expect(valid('')).toBe(false);
  });
});
