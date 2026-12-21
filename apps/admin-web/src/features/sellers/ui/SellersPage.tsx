import { useState } from 'react';
import { useTranslation } from 'react-i18next';
import { StatusBadge } from '@/shared/components/StatusBadge';
import { ConfirmModal } from '@/shared/components/ConfirmModal';
import { formatMoney } from '@/core/utils/money';
import { useApproveSeller, useSellers } from '../data/sellers.queries';
import { canApprove, missingChecks } from '../domain/verification';
import type { SellerStatus } from '../domain/seller';

const tone: Record<SellerStatus, 'warn' | 'good' | 'bad'> = { pending: 'warn', verified: 'good', suspended: 'bad' };

export function SellersPage() {
  const { t } = useTranslation();
  const { data, isLoading, isError } = useSellers();
  const approve = useApproveSeller();
  const [target, setTarget] = useState<string | null>(null);

  if (isLoading) return <p>{t('common.loading')}</p>;
  if (isError || !data) return <p role="alert">{t('common.error')}</p>;

  return (
    <section>
      <h1>{t('sellers.title')}</h1>
      <table>
        <thead>
          <tr><th>Name</th><th>Status</th><th>Sales</th><th>{t('sellers.missing')}</th><th /></tr>
        </thead>
        <tbody>
          {data.map((s) => (
            <tr key={s.id}>
              <td>{s.legalName}</td>
              <td><StatusBadge label={t(`sellers.status.${s.status}`)} tone={tone[s.status]} /></td>
              <td>{formatMoney(s.lifetimeSales)}</td>
              <td>{missingChecks(s).join(', ') || '-'}</td>
              <td><button disabled={!canApprove(s)} onClick={() => setTarget(s.id)}>Approve</button></td>
            </tr>
          ))}
        </tbody>
      </table>
      <ConfirmModal
        open={!!target}
        title="Approve seller?"
        onCancel={() => setTarget(null)}
        onConfirm={() => { if (target) approve.mutate(target); setTarget(null); }}
      />
    </section>
  );
}
