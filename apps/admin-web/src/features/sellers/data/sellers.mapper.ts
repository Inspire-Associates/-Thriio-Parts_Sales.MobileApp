import type { Seller } from '../domain/seller';

// API response shape. Replaced by the generated ts_client type once openapi.yaml exists.
export type SellerDto = {
  id: string;
  legal_name: string;
  registration_no: string;
  vat_no?: string;
  status: Seller['status'];
  created_at: string;
  lifetime_sales_cents: number;
  currency: string;
  checks: Seller['checks'];
};

export const toSeller = (d: SellerDto): Seller => ({
  id: d.id,
  legalName: d.legal_name,
  registrationNo: d.registration_no,
  vatNo: d.vat_no,
  status: d.status,
  createdAt: d.created_at,
  checks: d.checks,
  lifetimeSales: { cents: d.lifetime_sales_cents, currency: d.currency },
});
