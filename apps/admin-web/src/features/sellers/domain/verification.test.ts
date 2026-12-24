import { describe, expect, it } from "vitest";
import {
  approvalBlockers,
  canApprove,
  canReject,
  documentSlug,
} from "./verification";
import type { SellerDocument } from "./seller";

const doc = (
  type: SellerDocument["type"],
  status: "PENDING" | "APPROVED" | "REJECTED",
): SellerDocument => ({
  type,
  uploaded: true,
  fileName: "f.pdf",
  contentType: "application/pdf",
  size: 1,
  status,
  rejectionReason: null,
  uploadedAt: "2026-01-01T00:00:00Z",
  reviewedAt: null,
});

const allApproved = [
  doc("BUSINESS_REGISTRATION", "APPROVED"),
  doc("TAX_CERTIFICATE", "APPROVED"),
  doc("REPRESENTATIVE_ID", "APPROVED"),
];

describe("canApprove", () => {
  it("allows an application in review with every document approved", () =>
    expect(canApprove({ status: "UNDER_REVIEW", documents: allApproved })).toBe(
      true,
    ));

  it("blocks while a document is pending, refused or missing", () => {
    const documents: SellerDocument[] = [
      doc("BUSINESS_REGISTRATION", "PENDING"),
      doc("TAX_CERTIFICATE", "REJECTED"),
      { type: "REPRESENTATIVE_ID", uploaded: false },
    ];
    expect(canApprove({ status: "SUBMITTED", documents })).toBe(false);
    expect(approvalBlockers(documents)).toEqual({
      missing: ["REPRESENTATIVE_ID"],
      pending: ["BUSINESS_REGISTRATION"],
      rejected: ["TAX_CERTIFICATE"],
    });
  });

  it("blocks applications that are not in review", () => {
    for (const status of ["DRAFT", "VERIFIED", "REJECTED"] as const) {
      expect(canApprove({ status, documents: allApproved })).toBe(false);
      expect(canReject({ status })).toBe(false);
    }
  });
});

describe("documentSlug", () => {
  it("matches the API path", () =>
    expect(documentSlug("TAX_CERTIFICATE")).toBe("tax-certificate"));
});
