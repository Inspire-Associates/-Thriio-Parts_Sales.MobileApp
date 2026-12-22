import { useTranslation } from 'react-i18next';

export function ComingSoon({ titleKey }: { titleKey: string }) {
  const { t } = useTranslation();
  return (
    <section>
      <h1 className="text-page">{t(titleKey)}</h1>
      <div className="mt-5 rounded-xl border border-dashed border-border bg-surface p-8 text-center sm:p-12 text-muted">
        {t('app.comingSoon')}
      </div>
    </section>
  );
}
