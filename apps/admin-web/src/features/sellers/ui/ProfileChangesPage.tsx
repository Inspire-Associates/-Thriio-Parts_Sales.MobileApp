import { useState } from "react";
import { useNavigate } from "@tanstack/react-router";
import { useTranslation } from "react-i18next";
import { ConfirmModal } from "@/shared/components/ConfirmModal";
import { Alert } from "@/shared/components/feedback/Alert";
import { LoadingSpinner } from "@/shared/components/feedback/LoadingSpinner";
import { Button } from "@/shared/components/ui/Button";
import { Card } from "@/shared/components/ui/Card";
import {
  useApproveProfileChange,
  useProfileChanges,
  useRejectProfileChange,
} from "../data/profile-changes";
import type { ProfileChange } from "../domain/profile-change";
import { ReasonModal } from "./ReasonModal";
import { dateTime, errorText } from "./labels";

/** Sellers' name and phone changes: nothing changes on the account until one is approved here. */
export function ProfileChangesPage() {
  const { t, i18n } = useTranslation();
  const navigate = useNavigate();
  const { data, isLoading, isError, error } = useProfileChanges();
  const approve = useApproveProfileChange();
  const reject = useRejectProfileChange();
  const [approving, setApproving] = useState<ProfileChange | null>(null);
  const [refusing, setRefusing] = useState<ProfileChange | null>(null);
  const [actionError, setActionError] = useState<string | null>(null);

  const doApprove = () => {
    if (!approving) return;
    approve.mutate(
      { id: approving.id },
      {
        onSuccess: () => setApproving(null),
        onError: (e) => {
          setApproving(null);
          setActionError(errorText(t, e));
        },
      },
    );
  };

  const doReject = (reason: string) => {
    if (!refusing) return;
    reject.mutate(
      { id: refusing.id, reason },
      {
        onSuccess: () => setRefusing(null),
        onError: (e) => {
          setRefusing(null);
          setActionError(errorText(t, e));
        },
      },
    );
  };

  return (
    <section>
      <div className="mb-5 flex flex-col gap-4 md:flex-row md:items-end md:justify-between">
        <div className="min-w-0">
          <h1 className="text-page">{t("profileChanges.title")}</h1>
          <p className="mt-1 text-muted">{t("profileChanges.subtitle")}</p>
        </div>
        <Button
          variant="outline"
          onClick={() => void navigate({ to: "/sellers" })}
        >
          {t("profileChanges.back")}
        </Button>
      </div>

      {actionError && <Alert tone="error">{actionError}</Alert>}

      <Card className="overflow-hidden">
        {isLoading ? (
          <LoadingSpinner block />
        ) : isError || !data ? (
          <div className="p-5">
            <Alert tone="error">{errorText(t, error)}</Alert>
          </div>
        ) : data.items.length === 0 ? (
          <div className="px-4 py-12 text-center text-muted">
            {t("profileChanges.empty")}
          </div>
        ) : (
          <ul className="divide-y divide-border">
            {data.items.map((change) => (
              <li
                key={change.id}
                className="grid gap-3 px-4 py-4 md:grid-cols-[1fr_auto] md:items-center"
              >
                <div className="min-w-0 text-supporting">
                  <div className="truncate font-semibold text-heading">
                    {change.email}
                  </div>
                  <div className="text-sm">
                    <span className="text-muted">
                      {t("profileChanges.name")}:
                    </span>{" "}
                    {change.current.fullName} →{" "}
                    <strong>{change.requested.fullName}</strong>
                  </div>
                  <div className="text-sm">
                    <span className="text-muted">
                      {t("profileChanges.phone")}:
                    </span>{" "}
                    {change.current.phone ?? "-"} →{" "}
                    <strong>{change.requested.phone}</strong>
                  </div>
                  <div className="text-xs text-muted">
                    {dateTime(change.requestedAt, i18n.language)}
                  </div>
                </div>
                <div className="flex gap-2">
                  <Button variant="outline" onClick={() => setRefusing(change)}>
                    {t("profileChanges.reject")}
                  </Button>
                  <Button variant="navy" onClick={() => setApproving(change)}>
                    {t("profileChanges.approve")}
                  </Button>
                </div>
              </li>
            ))}
          </ul>
        )}
      </Card>

      <ConfirmModal
        open={approving !== null}
        title={t("profileChanges.approveTitle")}
        body={t("profileChanges.approveBody")}
        confirmLabel={t("profileChanges.approve")}
        tone="navy"
        busy={approve.isPending}
        onConfirm={doApprove}
        onCancel={() => setApproving(null)}
      />
      <ReasonModal
        open={refusing !== null}
        title={t("profileChanges.rejectTitle")}
        hint={t("profileChanges.rejectHint")}
        confirmLabel={t("profileChanges.reject")}
        suggestions={[]}
        busy={reject.isPending}
        onConfirm={doReject}
        onCancel={() => setRefusing(null)}
      />
    </section>
  );
}
