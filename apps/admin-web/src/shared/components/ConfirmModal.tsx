import { useTranslation } from 'react-i18next';

// Every irreversible action (approve, refund, rotate key) goes through this. The API writes the audit entry.
export function ConfirmModal(props: { open: boolean; title: string; body?: string; onConfirm: () => void; onCancel: () => void }) {
  const { t } = useTranslation();
  if (!props.open) return null;
  return (
    <div role="dialog" aria-modal="true" aria-label={props.title}
      style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,.5)', display: 'grid', placeItems: 'center' }}>
      <div style={{ background: '#fff', color: '#111', padding: 24, borderRadius: 8, minWidth: 320 }}>
        <h2>{props.title}</h2>
        {props.body && <p>{props.body}</p>}
        <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end' }}>
          <button onClick={props.onCancel}>{t('common.cancel')}</button>
          <button onClick={props.onConfirm}>{t('common.confirm')}</button>
        </div>
      </div>
    </div>
  );
}
