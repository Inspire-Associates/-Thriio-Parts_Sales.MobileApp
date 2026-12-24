// Shapes of GET /admin/sellers and GET /admin/sellers/:id. Dates are UTC ISO strings.

export type SellerStatus =
  "DRAFT" | "SUBMITTED" | "UNDER_REVIEW" | "VERIFIED" | "REJECTED";

/** The list tabs: the review queue (SUBMITTED + UNDER_REVIEW) or one status. */
export type SellerFilter = "TO_REVIEW" | "VERIFIED" | "REJECTED" | "DRAFT";

export type DocumentType =
  "BUSINESS_REGISTRATION" | "TAX_CERTIFICATE" | "REPRESENTATIVE_ID";
export type DocumentStatus = "PENDING" | "APPROVED" | "REJECTED";

export const DOCUMENT_TYPES: DocumentType[] = [
  "BUSINESS_REGISTRATION",
  "TAX_CERTIFICATE",
  "REPRESENTATIVE_ID",
];

export type SellerSummary = {
  id: string;
  applicationId: string;
  businessName: string;
  businessType: string;
  contactName: string;
  email: string;
  country: string;
  registrationNumber: string | null;
  status: SellerStatus;
  submittedAt: string | null;
  reviewedAt: string | null;
  documents: {
    required: number;
    uploaded: number;
    approved: number;
    rejected: number;
  };
};

export type SellerPage = {
  items: SellerSummary[];
  total: number;
  page: number;
  pageSize: number;
  counts: Record<SellerStatus | "TO_REVIEW", number>;
};

export type SellerDocument =
  | { type: DocumentType; uploaded: false }
  | {
      type: DocumentType;
      uploaded: true;
      fileName: string;
      contentType: string;
      size: number;
      status: DocumentStatus;
      rejectionReason: string | null;
      uploadedAt: string;
      reviewedAt: string | null;
    };

export type Address = {
  streetNumber: string;
  line1: string;
  line2: string | null;
  postalCode: string;
  city: string;
  country: string;
};

export type ReviewEvent = {
  action: string;
  adminName: string;
  details: { type?: DocumentType; reason?: string } | null;
  at: string;
};

export type Blockers = {
  missing: DocumentType[];
  pending: DocumentType[];
  rejected: DocumentType[];
};

export type SellerApplication = {
  id: string;
  applicationId: string;
  status: SellerStatus;
  businessName: string;
  businessType: string;
  country: string;
  address: Address;
  registrationNumber: string | null;
  vatRegistered: boolean | null;
  vatNumber: string | null;
  contact: {
    name: string;
    email: string;
    phone: string | null;
    accountCreatedAt: string;
  };
  createdAt: string;
  submittedAt: string | null;
  reviewStartedAt: string | null;
  verifiedAt: string | null;
  reviewedAt: string | null;
  reviewedBy: string | null;
  rejectionReason: string | null;
  documents: SellerDocument[];
  blockers: Blockers;
  history: ReviewEvent[];
};
