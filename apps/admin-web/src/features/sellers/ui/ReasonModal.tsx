import { useEffect, useState } from "react";
import { useTranslation } from "react-i18next";
import { ConfirmModal } from "@/shared/components/ConfirmModal";
import { Alert } from "@/shared/components/feedback/Alert";
import { Field, Textarea } from "@/shared/components/ui/Input";

const MIN = 5;
const MAX = 1000;

/** Refusing needs a reason: the seller reads it and fixes the application. */
export function ReasonModal(props: {
  open: boolean;
  title: string;
  hint: string;
  confirmLabel: string;
  suggestions: string[];
  busy: boolean;
  error?: string | null;
  onConfirm: (reason: string) => void;
  onCancel: () => void;
}) {
  const { t } = useTranslation();
  const [reason, setReason] = useState("");
  useEffect(() => {
    if (props.open) setReason("");
  }, [props.open]);
  const trimmed = reason.trim();

  return (
    <ConfirmModal
      open={props.open}
      title={props.title}
      tone="danger"
      busy={props.busy}
      confirmLabel={props.confirmLabel}
      confirmDisabled={trimmed.length < MIN}
      onCancel={props.onCancel}
      onConfirm={() => props.onConfirm(trimmed)}
      body={
        <div className="grid gap-3">
          {props.error && <Alert tone="error">{props.error}</Alert>}
          <p className="text-muted">{props.hint}</p>
          <div className="flex flex-wrap gap-1.5">
            {props.suggestions.map((s) => (
              <button
                key={s}
                type="button"
                onClick={() => setReason(s)}
                className="rounded-full border border-border bg-lavender/60 px-3 py-1.5 text-left text-xs font-medium text-heading transition-colors hover:border-secondary hover:bg-lavender"
              >
                {s}
              </button>
            ))}
          </div>
          <Field
            label={t("sellers.reason")}
            hint={t("sellers.reasonHint", {
              min: MIN,
              count: trimmed.length,
              max: MAX,
            })}
          >
            <Textarea
              maxLength={MAX}
              value={reason}
              onChange={(e) => setReason(e.target.value)}
              autoFocus
            />
          </Field>
        </div>
      }
    />
  );
}
