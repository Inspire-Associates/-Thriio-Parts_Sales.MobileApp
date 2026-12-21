import type { TFunction } from 'i18next';
import { ApiError } from '@/core/api/client';
import { formatDateTime } from '@/core/utils/dates';
import type { Tone } from '@/shared/components/StatusBadge';
import type { DocumentStatus, SellerStatus } from '../domain/seller';

export const statusTone: Record<SellerStatus, Tone> = {
  DRAFT: 'neutral',
  SUBMITTED: 'info',
  UNDER_REVIEW: 'warn',
  VERIFIED: 'good',
  REJECTED: 'bad',
};

export const documentTone: Record<DocumentStatus, Tone> = {
  PENDING: 'warn',
  APPROVED: 'good',
  REJECTED: 'bad',
};

export const dateTime = (iso: string | null | undefined, language: string) =>
  iso ? formatDateTime(iso, language === 'fr' ? 'fr-FR' : 'en-GB') : '-';

export const fileSize = (bytes: number) =>
  bytes < 1024 * 1024 ? `${Math.max(1, Math.round(bytes / 1024))} KB` : `${(bytes / 1024 / 1024).toFixed(1)} MB`;

/** A known API error code in words, or the generic message. */
export function errorText(t: TFunction, error: unknown) {
  const code = error instanceof ApiError ? error.code : 'UNKNOWN';
  const key = `sellers.errors.${code}`;
  const text = t(key);
  return text === key ? t('common.error') : text;
}
