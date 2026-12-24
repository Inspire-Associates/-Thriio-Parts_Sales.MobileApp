import { useState, type ReactNode } from "react";
import { Link, useParams } from "@tanstack/react-router";
import { useTranslation } from "react-i18next";
import { ConfirmModal } from "@/shared/components/ConfirmModal";
import { Alert } from "@/shared/components/feedback/Alert";
import { LoadingSpinner } from "@/shared/components/feedback/LoadingSpinner";
import { StatusBadge } from "@/shared/components/StatusBadge";
import { Button } from "@/shared/components/ui/Button";
import { Card, CardBody, CardHeader } from "@/shared/components/ui/Card";
import {
  useApproveSeller,
  useRejectSeller,
  useReviewDocument,
  useSeller,
} from "../data/sellers.queries";
import type {
  DocumentType,
  SellerApplication,
  SellerDocument,
} from "../domain/seller";
import {
  approvalBlockers,
  canApprove,
  canReject,
  hasBlockers,
  inReview,
} from "../domain/verification";
import { DocumentPreview } from "./DocumentPreview";
import { ReasonModal } from "./ReasonModal";
import {
  dateTime,
  documentTone,
  errorText,
  fileSize,
  statusTone,
} from "./labels";

type Uploaded = Extract<SellerDocument, { uploaded: true }>;

/** One application: check the documents against the details, then approve or reject. */
export function SellerReviewPage() {
  const { sellerId = "" } = useParams({ strict: false }) as {
    sellerId?: string;
  };
  const { t } = useTranslation();
  const { data, isLoading, isError, error } = useSeller(sellerId);

  if (isLoading) return <LoadingSpinner block />;
  if (isError || !data) {
    return (
      <section className="grid grid-cols-1 gap-4">
        <BackLink />
        <Alert tone="error">{errorText(t, error)}</Alert>
      </section>
    );
  }
  return <Review application={data} />;
}

function BackLink() {
  const { t } = useTranslation();
  return (
    <Link
      to="/sellers"
      className="w-fit text-supporting font-medium text-muted hover:text-heading"
    >
      ← {t("sellers.back")}
    </Link>
  );
}

function Review({ application: a }: { application: SellerApplication }) {
  const { t, i18n } = useTranslation();
  const reviewDocument = useReviewDocument(a.id);
  const approve = useApproveSeller(a.id);
  const reject = useRejectSeller(a.id);

  const [preview, setPreview] = useState<Uploaded | null>(null);
  const [refusing, setRefusing] = useState<DocumentType | null>(null);
  const [confirmApprove, setConfirmApprove] = useState(false);
  const [rejecting, setRejecting] = useState(false);

  const open = inReview(a.status);
  const blockers = approvalBlockers(a.documents);
  const when = (iso: string | null) => dateTime(iso, i18n.language);
  const docName = (type: DocumentType) => t(`sellers.documents.${type}`);
  const lastError = reviewDocument.error ?? approve.error ?? reject.error;
  const decisionSuggestions = t("sellers.rejectSuggestions", {
    returnObjects: true,
  }) as string[];
  const documentSuggestions = t("sellers.documentSuggestions", {
    returnObjects: true,
  }) as string[];

  return (
    <section className="grid grid-cols-1 gap-4">
      <BackLink />

      <div className="flex flex-col gap-4 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
        <div className="min-w-0">
          <div className="flex flex-wrap items-center gap-x-3 gap-y-1.5">
            <h1 className="text-page break-words">{a.businessName}</h1>
            <StatusBadge
              label={t(`sellers.status.${a.status}`)}
              tone={statusTone[a.status]}
            />
          </div>
          <p className="mt-1 text-muted">
            {a.applicationId} ·{" "}
            {t(`sellers.businessTypes.${a.businessType}`, a.businessType)} ·{" "}
            {a.country}
          </p>
        </div>
        {open && (
          <div className="grid grid-cols-2 gap-2 sm:flex">
            <Button
              variant="danger"
              disabled={!canReject(a)}
              onClick={() => setRejecting(true)}
            >
              {t("sellers.reject")}
            </Button>
            <Button
              variant="success"
              disabled={!canApprove(a)}
              onClick={() => setConfirmApprove(true)}
            >
              {t("sellers.approve")}
            </Button>
          </div>
        )}
      </div>

      <Outcome
        application={a}
        blockers={hasBlockers(blockers) ? blockers : null}
        docName={docName}
        when={when}
      />
      {lastError && !rejecting && !refusing && (
        <Alert tone="error">{errorText(t, lastError)}</Alert>
      )}

      <div className="grid grid-cols-1 items-start gap-4 lg:grid-cols-[minmax(0,1.5fr)_minmax(0,1fr)]">
        <div className="grid grid-cols-1 gap-4">
          <Card>
            <CardHeader
              title={t("sellers.documentsTitle")}
              aside={t("sellers.documentsHint")}
            />
            <ul className="divide-y divide-border">
              {a.documents.map((d) => (
                <li
                  key={d.type}
                  className="flex flex-col gap-3 px-4 py-4 sm:flex-row sm:items-center sm:gap-4 sm:px-5"
                >
                  <div className="min-w-0 flex-1">
                    <div className="flex flex-wrap items-center gap-2.5">
                      <span className="font-semibold text-heading">
                        {docName(d.type)}
                      </span>
                      {d.uploaded ? (
                        <StatusBadge
                          label={t(`sellers.documentStatus.${d.status}`)}
                          tone={documentTone[d.status]}
                        />
                      ) : (
                        <StatusBadge
                          label={t("sellers.documentStatus.MISSING")}
                          tone="bad"
                        />
                      )}
                    </div>
                    {d.uploaded && (
                      <div className="mt-1 truncate text-xs text-muted">
                        {d.fileName} · {fileSize(d.size, i18n.language)} ·{" "}
                        {t("sellers.uploaded", { date: when(d.uploadedAt) })}
                      </div>
                    )}
                    {d.uploaded &&
                      d.status === "REJECTED" &&
                      d.rejectionReason && (
                        <div className="mt-1.5 text-error">
                          “{d.rejectionReason}”
                        </div>
                      )}
                  </div>
                  {d.uploaded && (
                    <div className="flex shrink-0 flex-wrap gap-1.5">
                      <Button size="sm" onClick={() => setPreview(d)}>
                        {t("sellers.view")}
                      </Button>
                      {open && (
                        <>
                          <Button
                            size="sm"
                            variant="danger"
                            disabled={
                              d.status === "REJECTED" ||
                              reviewDocument.isPending
                            }
                            onClick={() => setRefusing(d.type)}
                          >
                            {t("sellers.refuse")}
                          </Button>
                          <Button
                            size="sm"
                            variant="success"
                            disabled={
                              d.status === "APPROVED" ||
                              reviewDocument.isPending
                            }
                            onClick={() =>
                              reviewDocument.mutate({
                                type: d.type,
                                decision: "APPROVED",
                              })
                            }
                          >
                            {t("sellers.accept")}
                          </Button>
                        </>
                      )}
                    </div>
                  )}
                </li>
              ))}
            </ul>
          </Card>

          <Card>
            <CardHeader title={t("sellers.businessTitle")} />
            <CardBody>
              <dl className="grid grid-cols-1 gap-x-4 gap-y-1 sm:grid-cols-[180px_1fr] sm:gap-y-2.5">
                <Detail label={t("sellers.fields.businessName")}>
                  {a.businessName}
                </Detail>
                <Detail label={t("sellers.fields.businessType")}>
                  {t(`sellers.businessTypes.${a.businessType}`, a.businessType)}
                </Detail>
                <Detail label={t("sellers.fields.registrationNumber")}>
                  <span className="tabular-nums">
                    {a.registrationNumber ?? "-"}
                  </span>
                </Detail>
                <Detail label={t("sellers.fields.vatNumber")}>
                  {a.vatNumber ?? t("sellers.fields.notVatRegistered")}
                </Detail>
                <Detail label={t("sellers.fields.address")}>
                  {a.address.streetNumber} {a.address.line1}
                  {a.address.line2 && (
                    <>
                      <br />
                      {a.address.line2}
                    </>
                  )}
                  <br />
                  {a.address.postalCode} {a.address.city}, {a.address.country}
                </Detail>
              </dl>
            </CardBody>
          </Card>
        </div>

        <div className="grid grid-cols-1 gap-4">
          <Card>
            <CardHeader title={t("sellers.contactTitle")} />
            <CardBody>
              <dl className="grid grid-cols-1 gap-x-4 gap-y-1 sm:grid-cols-[110px_1fr] sm:gap-y-2.5">
                <Detail label={t("sellers.fields.name")}>
                  {a.contact.name}
                </Detail>
                <Detail label={t("sellers.fields.email")}>
                  <a
                    className="break-all text-dark-teal hover:underline"
                    href={`mailto:${a.contact.email}`}
                  >
                    {a.contact.email}
                  </a>
                </Detail>
                <Detail label={t("sellers.fields.phone")}>
                  {a.contact.phone ?? "-"}
                </Detail>
              </dl>
            </CardBody>
          </Card>

          <Card>
            <CardHeader title={t("sellers.timelineTitle")} />
            <CardBody>
              <ol className="relative grid gap-4 border-l-2 border-border pl-5">
                {a.history.map((e, i) => (
                  <TimelineItem
                    key={i}
                    dot={
                      e.action.endsWith("reject") ? "bg-error" : "bg-success"
                    }
                    title={t(`sellers.events.${e.action}`, {
                      document: e.details?.type ? docName(e.details.type) : "",
                    })}
                    quote={e.details?.reason}
                    meta={`${e.adminName} · ${when(e.at)}`}
                  />
                ))}
                {a.submittedAt && (
                  <TimelineItem
                    dot="bg-info"
                    title={t("sellers.events.submitted")}
                    meta={`${a.contact.name} · ${when(a.submittedAt)}`}
                  />
                )}
                <TimelineItem
                  dot="bg-muted"
                  title={t("sellers.events.created")}
                  meta={when(a.createdAt)}
                />
              </ol>
            </CardBody>
          </Card>
        </div>
      </div>

      {preview && (
        <DocumentPreview
          sellerId={a.id}
          type={preview.type}
          fileName={preview.fileName}
          contentType={preview.contentType}
          onClose={() => setPreview(null)}
        />
      )}

      <ReasonModal
        open={!!refusing}
        title={
          refusing
            ? t("sellers.refuseTitle", { document: docName(refusing) })
            : ""
        }
        hint={t("sellers.refuseHint")}
        confirmLabel={t("sellers.refuse")}
        suggestions={documentSuggestions}
        busy={reviewDocument.isPending}
        error={
          refusing && reviewDocument.error
            ? errorText(t, reviewDocument.error)
            : null
        }
        onCancel={() => {
          setRefusing(null);
          reviewDocument.reset();
        }}
        onConfirm={(reason) =>
          refusing &&
          reviewDocument.mutate(
            { type: refusing, decision: "REJECTED", reason },
            { onSuccess: () => setRefusing(null) },
          )
        }
      />

      <ReasonModal
        open={rejecting}
        title={t("sellers.rejectTitle", { name: a.businessName })}
        hint={t("sellers.rejectHint")}
        confirmLabel={t("sellers.reject")}
        suggestions={decisionSuggestions}
        busy={reject.isPending}
        error={rejecting && reject.error ? errorText(t, reject.error) : null}
        onCancel={() => {
          setRejecting(false);
          reject.reset();
        }}
        onConfirm={(reason) =>
          reject.mutate(reason, { onSuccess: () => setRejecting(false) })
        }
      />

      <ConfirmModal
        open={confirmApprove}
        title={t("sellers.approveTitle", { name: a.businessName })}
        body={t("sellers.approveBody")}
        confirmLabel={t("sellers.approve")}
        tone="success"
        busy={approve.isPending}
        onCancel={() => setConfirmApprove(false)}
        onConfirm={() =>
          approve.mutate(undefined, {
            onSettled: () => setConfirmApprove(false),
          })
        }
      />
    </section>
  );
}

function Detail({ label, children }: { label: string; children: ReactNode }) {
  return (
    <>
      <dt className="text-xs text-muted sm:text-sm">{label}</dt>
      <dd className="m-0 mb-2 break-words text-ink sm:mb-0">{children}</dd>
    </>
  );
}

function TimelineItem(props: {
  dot: string;
  title: string;
  quote?: string;
  meta: string;
}) {
  return (
    <li className="relative">
      <span
        className={`absolute top-1.5 -left-[27px] size-2.5 rounded-full ring-4 ring-surface ${props.dot}`}
      />
      <div className="font-semibold text-heading">{props.title}</div>
      {props.quote && <div className="text-muted">“{props.quote}”</div>}
      <div className="text-xs text-muted">{props.meta}</div>
    </li>
  );
}

/** Where the application stands, and what is left to do. */
function Outcome(props: {
  application: SellerApplication;
  blockers: ReturnType<typeof approvalBlockers> | null;
  docName: (type: DocumentType) => string;
  when: (iso: string | null) => string;
}) {
  const { t } = useTranslation();
  const { application: a, blockers, docName, when } = props;
  const list = (types: DocumentType[]) => types.map(docName).join(", ");

  switch (a.status) {
    case "VERIFIED":
      return (
        <Alert tone="success">
          {t("sellers.outcome.verified", {
            date: when(a.verifiedAt),
            name: a.reviewedBy ?? "-",
          })}
        </Alert>
      );
    case "REJECTED":
      return (
        <Alert tone="error">
          <strong>
            {t("sellers.outcome.rejected", {
              date: when(a.reviewedAt),
              name: a.reviewedBy ?? "-",
            })}
          </strong>
          {a.rejectionReason && (
            <div className="mt-1">“{a.rejectionReason}”</div>
          )}
          <div className="mt-1">{t("sellers.outcome.canResubmit")}</div>
        </Alert>
      );
    case "DRAFT":
      return <Alert tone="info">{t("sellers.outcome.draft")}</Alert>;
    default:
      return blockers ? (
        <Alert tone="warning">
          <strong>{t("sellers.outcome.toDo")}</strong>
          <ul className="mt-1.5 list-disc pl-5">
            {blockers.pending.length > 0 && (
              <li>
                {t("sellers.outcome.pending", {
                  documents: list(blockers.pending),
                })}
              </li>
            )}
            {blockers.rejected.length > 0 && (
              <li>
                {t("sellers.outcome.refused", {
                  documents: list(blockers.rejected),
                })}
              </li>
            )}
            {blockers.missing.length > 0 && (
              <li>
                {t("sellers.outcome.missing", {
                  documents: list(blockers.missing),
                })}
              </li>
            )}
          </ul>
        </Alert>
      ) : (
        <Alert tone="success">{t("sellers.outcome.ready")}</Alert>
      );
  }
}
