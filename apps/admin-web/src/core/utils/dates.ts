import i18n, { localeOf } from '@/core/i18n';

// API sends UTC ISO strings; format to local time only here, in the admin's language.
export const formatDateTime = (iso: string, language = i18n.language) =>
  new Intl.DateTimeFormat(localeOf(language), { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(iso));
