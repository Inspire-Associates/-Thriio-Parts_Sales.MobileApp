import {
  DOCUMENT_TYPES,
  type Blockers,
  type SellerApplication,
  type SellerDocument,
  type SellerStatus,
} from "./seller";

/** An admin can decide only while the application waits for review. The API checks it too. */
export const inReview = (status: SellerStatus) =>
  status === "SUBMITTED" || status === "UNDER_REVIEW";

/** Same rule as the API: every required document uploaded and approved. */
export function approvalBlockers(documents: SellerDocument[]): Blockers {
  const status = (type: string) => {
    const d = documents.find((doc) => doc.type === type);
    return d && d.uploaded ? d.status : undefined;
  };
  return {
    missing: DOCUMENT_TYPES.filter((type) => !status(type)),
    pending: DOCUMENT_TYPES.filter((type) => status(type) === "PENDING"),
    rejected: DOCUMENT_TYPES.filter((type) => status(type) === "REJECTED"),
  };
}

export const hasBlockers = (b: Blockers) =>
  b.missing.length + b.pending.length + b.rejected.length > 0;

export const canApprove = (
  s: Pick<SellerApplication, "status" | "documents">,
) => inReview(s.status) && !hasBlockers(approvalBlockers(s.documents));

export const canReject = (s: Pick<SellerApplication, "status">) =>
  inReview(s.status);

/** In API paths: /admin/sellers/:id/documents/tax-certificate */
export const documentSlug = (type: string) =>
  type.toLowerCase().replace(/_/g, "-");
