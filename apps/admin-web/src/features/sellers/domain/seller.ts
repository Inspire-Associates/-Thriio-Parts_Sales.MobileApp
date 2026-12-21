import type { Money } from '@/core/utils/money';

export type SellerStatus = 'pending' | 'verified' | 'suspended';
export type VerificationCheck = 'identity' | 'bank' | 'registration' | 'address';

export type Seller = {
  id: string;
  legalName: string;
  registrationNo: string;
  vatNo?: string;
  status: SellerStatus;
  createdAt: string; // UTC ISO
  lifetimeSales: Money;
  checks: Record<VerificationCheck, boolean>;
};
