import type { TransformFnParams } from 'class-transformer';

/**
 * An international number of a supported country, once [normalizePhone]d:
 * France +33 and Switzerland +41 (9 digits), Belgium +32 (8-9),
 * Luxembourg +352 (4-11), Monaco +377 (8-9).
 */
export const PHONE_PATTERN =
  /^\+(33[1-9]\d{8}|32[1-9]\d{7,8}|352[1-9]\d{3,10}|41[1-9]\d{8}|377[1-9]\d{7,8})$/;

/** "+33 (0)6 12 34 56 78" or "0033 6.12.34.56.78" -> "+33612345678". */
export function normalizePhone(value: string) {
  let phone = value.replace(/[\s().-]/g, '');
  if (phone.startsWith('00')) phone = `+${phone.slice(2)}`;
  // The 0 dialled at home in France, Belgium and Switzerland.
  return phone.replace(/^\+(33|32|41)0/, '+$1');
}

export const phoneValue = ({ value }: TransformFnParams): unknown =>
  typeof value === 'string' ? normalizePhone(value) : value;

/**
 * EU / Swiss VAT numbers of the supported countries, written without
 * spaces, dots or hyphens (see [normalizeVat]):
 * - FR (and Monaco, which uses French numbers): FR + 2 keys + 9-digit SIREN
 * - BE: BE + 10 digits starting with 0 or 1
 * - LU: LU + 8 digits
 * - CH: CHE + 9 digits, optionally followed by MWST / TVA / IVA
 */
export const VAT_PATTERN =
  /^(FR[0-9A-Z]{2}\d{9}|BE[01]\d{9}|LU\d{8}|CHE\d{9}(MWST|TVA|IVA)?)$/;

/** "fr 44 732.829.320" -> "FR44732829320". */
export function normalizeVat(value: string) {
  return value.replace(/[\s.-]/g, '').toUpperCase();
}

export const trimValue = ({ value }: TransformFnParams): unknown =>
  typeof value === 'string' ? value.trim() : value;

export const vatValue = ({ value }: TransformFnParams): unknown =>
  typeof value === 'string' ? normalizeVat(value) : value;

/** A house number: "12", "12B", "12 bis", "4-6", "117/3". */
export const STREET_NUMBER_PATTERN = /^\d{1,5}[A-Za-z0-9 /-]{0,12}$/;
