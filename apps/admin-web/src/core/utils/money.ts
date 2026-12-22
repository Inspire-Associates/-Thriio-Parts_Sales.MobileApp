import i18n, { localeOf } from '@/core/i18n';

// Money is integer cents + currency code, never floats.
export type Money = { cents: number; currency: string };

export const formatMoney = ({ cents, currency }: Money, language = i18n.language) =>
  new Intl.NumberFormat(localeOf(language), { style: 'currency', currency }).format(cents / 100);

/** A file size in the admin's language: "120 KB" in English, "120 ko" in French. */
export const formatFileSize = (bytes: number, language = i18n.language) => {
  const megabytes = bytes >= 1024 * 1024;
  return new Intl.NumberFormat(localeOf(language), {
    style: 'unit',
    unit: megabytes ? 'megabyte' : 'kilobyte',
    unitDisplay: 'short',
    maximumFractionDigits: megabytes ? 1 : 0,
  }).format(megabytes ? bytes / 1024 / 1024 : Math.max(1, Math.round(bytes / 1024)));
};
