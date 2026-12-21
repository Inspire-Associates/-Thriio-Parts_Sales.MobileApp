// API sends UTC ISO strings; format to local time only here.
export const formatDateTime = (iso: string, locale = 'fr-FR') =>
  new Intl.DateTimeFormat(locale, { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(iso));
