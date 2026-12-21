import type { Seller, VerificationCheck } from './seller';

export const missingChecks = (s: Seller): VerificationCheck[] =>
  (Object.keys(s.checks) as VerificationCheck[]).filter((k) => !s.checks[k]);

export const canApprove = (s: Seller) => s.status === 'pending' && missingChecks(s).length === 0;
