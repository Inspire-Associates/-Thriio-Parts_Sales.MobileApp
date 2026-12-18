import { HttpException, HttpStatus } from '@nestjs/common';

/**
 * Error codes the mobile app understands. Every error body is
 * `{ code, message }`; the app maps `code`, never `message`.
 */
export type ApiErrorCode =
  | 'INVALID_CODE'
  | 'EXPIRED_CODE'
  | 'TOO_MANY_ATTEMPTS'
  | 'TOO_MANY_REQUESTS'
  | 'EMAIL_ALREADY_USED'
  | 'COMPANY_NUMBER_ALREADY_USED'
  | 'ACCOUNT_NOT_FOUND'
  | 'EMAIL_NOT_VERIFIED'
  | 'INVALID_TOKEN'
  | 'PROVIDER_NOT_CONFIGURED'
  | 'VALIDATION_FAILED'
  | 'NOT_FOUND'
  | 'INVALID_IMAGE'
  | 'INVALID_FILE'
  | 'DOCUMENTS_MISSING'
  | 'AUTHORIZED_ID_REQUIRED'
  | 'APPLICATION_LOCKED'
  | 'FILE_TOO_LARGE'
  | 'FORBIDDEN'
  | 'ADDRESS_REQUIRED'
  | 'UNKNOWN_PART'
  | 'INVALID_CREDENTIALS'
  | 'WRONG_PASSWORD'
  | 'GEO_UNAVAILABLE'
  | 'INTERNAL';

export function apiError(
  status: HttpStatus,
  code: ApiErrorCode,
  message: string = code,
  details?: unknown,
): HttpException {
  return new HttpException({ code, message, details }, status);
}
