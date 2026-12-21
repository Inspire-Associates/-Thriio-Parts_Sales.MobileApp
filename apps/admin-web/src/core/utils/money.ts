// Money is integer cents + currency code, never floats.
export type Money = { cents: number; currency: string };

export const formatMoney = ({ cents, currency }: Money, locale = 'fr-FR') =>
  new Intl.NumberFormat(locale, { style: 'currency', currency }).format(cents / 100);
