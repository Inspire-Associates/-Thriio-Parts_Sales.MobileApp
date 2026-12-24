import { api, apiBlob, postJson } from "@/core/api/client";
import type {
  DocumentType,
  SellerApplication,
  SellerFilter,
  SellerPage,
} from "../domain/seller";
import { documentSlug } from "../domain/verification";

export type SellerListQuery = {
  status: SellerFilter;
  q?: string;
  page?: number;
};

const base = "/admin/sellers";

export const sellersApi = {
  list: ({ status, q, page }: SellerListQuery) => {
    const params = new URLSearchParams({ status, page: String(page ?? 1) });
    if (q) params.set("q", q);
    return api<SellerPage>(`${base}?${params}`);
  },
  get: (id: string) => api<SellerApplication>(`${base}/${id}`),
  documentFile: (id: string, type: DocumentType) =>
    apiBlob(`${base}/${id}/documents/${documentSlug(type)}/file`),
  reviewDocument: (
    id: string,
    type: DocumentType,
    decision: "APPROVED" | "REJECTED",
    reason?: string,
  ) =>
    postJson<SellerApplication>(
      `${base}/${id}/documents/${documentSlug(type)}/review`,
      { decision, reason },
    ),
  approve: (id: string) => postJson<SellerApplication>(`${base}/${id}/approve`),
  reject: (id: string, reason: string) =>
    postJson<SellerApplication>(`${base}/${id}/reject`, { reason }),
};
