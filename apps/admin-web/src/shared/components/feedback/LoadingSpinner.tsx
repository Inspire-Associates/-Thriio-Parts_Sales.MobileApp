import { useTranslation } from 'react-i18next';

export function LoadingSpinner({ block = false }: { block?: boolean }) {
  const { t } = useTranslation();
  const spinner = <span role="status" aria-label={t('common.loading')} className="block size-6 animate-spin rounded-full border-3 border-border border-t-accent" />;
  return block ? <div className="grid place-items-center p-12">{spinner}</div> : spinner;
}
