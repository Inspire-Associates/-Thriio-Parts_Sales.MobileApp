import { useState } from 'react';
import { useNavigate } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { Alert } from '@/shared/components/feedback/Alert';
import { LoadingSpinner } from '@/shared/components/feedback/LoadingSpinner';
import { StatusBadge } from '@/shared/components/StatusBadge';
import { Button } from '@/shared/components/ui/Button';
import { Card } from '@/shared/components/ui/Card';
import { cn } from '@/shared/components/ui/cn';
import { Input } from '@/shared/components/ui/Input';
import { Tabs } from '@/shared/components/ui/Tabs';
import { useDebounce } from '@/shared/hooks/useDebounce';
import { useSellers } from '../data/sellers.queries';
import type { SellerFilter, SellerSummary } from '../domain/seller';
import { dateTime, errorText, statusTone } from './labels';

const FILTERS: SellerFilter[] = ['TO_REVIEW', 'VERIFIED', 'REJECTED', 'DRAFT'];
const th = 'bg-background/60 px-4 py-2.5 text-left text-xs font-semibold tracking-wide text-muted uppercase';
const td = 'px-4 py-3 align-middle';

/** The verification queue: oldest submission first, then the other statuses. */
export function SellersPage() {
  const { t, i18n } = useTranslation();
  const navigate = useNavigate();
  const [filter, setFilter] = useState<SellerFilter>('TO_REVIEW');
  const [search, setSearch] = useState('');
  const [page, setPage] = useState(1);
  const q = useDebounce(search.trim(), 300);

  const { data, isLoading, isError, error, isFetching } = useSellers({ status: filter, q: q || undefined, page });
  const pages = data ? Math.max(1, Math.ceil(data.total / data.pageSize)) : 1;
  const open = (s: SellerSummary) => void navigate({ to: '/sellers/$sellerId', params: { sellerId: s.id } });

  return (
    <section>
      <div className="mb-5 flex items-end justify-between gap-4">
        <div>
          <h1 className="text-page">{t('sellers.title')}</h1>
          <p className="mt-1 text-muted">{t('sellers.subtitle')}</p>
        </div>
        <Input
          className="w-80"
          type="search"
          placeholder={t('sellers.search')}
          value={search}
          onChange={(e) => { setSearch(e.target.value); setPage(1); }}
        />
      </div>

      <Tabs
        value={filter}
        onChange={(f) => { setFilter(f); setPage(1); }}
        tabs={FILTERS.map((f) => ({ id: f, label: t(`sellers.filters.${f}`), count: data?.counts[f] }))}
      />

      <Card className={cn('overflow-hidden transition-opacity', isFetching && !isLoading && 'opacity-70')}>
        {isLoading ? (
          <LoadingSpinner block />
        ) : isError || !data ? (
          <div className="p-5"><Alert tone="error">{errorText(t, error)}</Alert></div>
        ) : data.items.length === 0 ? (
          <div className="px-4 py-12 text-center text-muted">{q ? t('sellers.emptySearch') : t(`sellers.empty.${filter}`)}</div>
        ) : (
          <>
            <table className="w-full border-collapse">
              <thead className="border-b border-border">
                <tr>
                  <th className={th}>{t('sellers.columns.business')}</th>
                  <th className={th}>{t('sellers.columns.contact')}</th>
                  <th className={th}>{t('sellers.columns.registration')}</th>
                  <th className={th}>{t('sellers.columns.documents')}</th>
                  <th className={th}>{filter === 'TO_REVIEW' ? t('sellers.columns.submitted') : t('sellers.columns.updated')}</th>
                  <th className={th}>{t('sellers.columns.status')}</th>
                  <th className={th} />
                </tr>
              </thead>
              <tbody className="divide-y divide-border">
                {data.items.map((s) => (
                  <tr key={s.id} className="cursor-pointer transition-colors hover:bg-background/60" onClick={() => open(s)}>
                    <td className={td}>
                      <div className="font-semibold text-heading">{s.businessName}</div>
                      <div className="text-xs text-muted">{s.applicationId} · {t(`sellers.businessTypes.${s.businessType}`, s.businessType)} · {s.country}</div>
                    </td>
                    <td className={td}>
                      <div>{s.contactName}</div>
                      <div className="text-xs text-muted">{s.email}</div>
                    </td>
                    <td className={cn(td, 'tabular-nums')}>{s.registrationNumber ?? <span className="text-muted">-</span>}</td>
                    <td className={cn(td, 'whitespace-nowrap')}>
                      <div>{t('sellers.documentsApproved', { approved: s.documents.approved, required: s.documents.required })}</div>
                      {s.documents.rejected > 0 && (
                        <div className="text-xs text-error">{t('sellers.documentsRefused', { count: s.documents.rejected })}</div>
                      )}
                    </td>
                    <td className={cn(td, 'whitespace-nowrap text-muted')}>{dateTime(filter === 'TO_REVIEW' ? s.submittedAt : (s.reviewedAt ?? s.submittedAt), i18n.language)}</td>
                    <td className={td}><StatusBadge label={t(`sellers.status.${s.status}`)} tone={statusTone[s.status]} /></td>
                    <td className={cn(td, 'text-right')}>
                      <Button size="sm" variant={filter === 'TO_REVIEW' ? 'navy' : 'outline'} onClick={(e) => { e.stopPropagation(); open(s); }}>
                        {filter === 'TO_REVIEW' ? t('sellers.review') : t('sellers.view')}
                      </Button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
            <div className="flex items-center justify-between border-t border-border px-4 py-3 text-muted">
              <span>{t('sellers.pageOf', { page: data.page, pages, total: data.total })}</span>
              <span className="flex gap-2">
                <Button size="sm" disabled={page <= 1} onClick={() => setPage(page - 1)}>{t('common.previous')}</Button>
                <Button size="sm" disabled={page >= pages} onClick={() => setPage(page + 1)}>{t('common.next')}</Button>
              </span>
            </div>
          </>
        )}
      </Card>
    </section>
  );
}
