import type { ReactNode } from 'react';
import { useTranslation } from 'react-i18next';
import { Modal } from './modals/Modal';
import { Button, type ButtonVariant } from './ui/Button';

// Every irreversible action (approve, refund, rotate key) goes through this. The API writes the audit entry.
export function ConfirmModal(props: {
  open: boolean;
  title: string;
  body?: ReactNode;
  confirmLabel?: string;
  tone?: Extract<ButtonVariant, 'primary' | 'navy' | 'success' | 'danger'>;
  busy?: boolean;
  /** Disables the confirm button, e.g. until a reason is typed. */
  confirmDisabled?: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}) {
  const { t } = useTranslation();
  return (
    <Modal
      open={props.open}
      title={props.title}
      locked={props.busy}
      onClose={props.onCancel}
      footer={
        <>
          <Button onClick={props.onCancel} disabled={props.busy}>{t('common.cancel')}</Button>
          <Button
            variant={props.tone === 'danger' ? 'destructive' : (props.tone ?? 'navy')}
            onClick={props.onConfirm}
            disabled={props.busy || props.confirmDisabled}
          >
            {props.busy ? t('common.working') : (props.confirmLabel ?? t('common.confirm'))}
          </Button>
        </>
      }
    >
      {props.body && <div className="text-sm text-ink">{props.body}</div>}
    </Modal>
  );
}
