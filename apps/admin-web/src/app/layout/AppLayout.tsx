import { Link, Outlet } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { access, type SectionId } from '@/app/access';
import { sessionStore, useSession } from '@/core/auth/session';
import { Button } from '@/shared/components/ui/Button';

const sectionPath: Record<SectionId, string> = {
  overview: '/', sellers: '/sellers', buyers: '/buyers', moderation: '/moderation', orders: '/orders',
  catalogue: '/catalogue', support: '/support', payouts: '/payouts', reports: '/reports',
  promotions: '/promotions', integrations: '/integrations', settings: '/settings', audit: '/audit',
};

export function Logo() {
  return <span className="grid size-8 place-items-center rounded-md bg-accent font-heading text-base font-extrabold text-inverse">T</span>;
}

export function AppLayout() {
  const { t, i18n } = useTranslation();
  const session = useSession();
  const sections = session ? access[session.role] : [];
  return (
    <div className="grid min-h-screen grid-cols-[248px_1fr]">
      <aside className="flex flex-col gap-6 bg-primary px-3 py-5 text-inverse">
        <div className="flex items-center gap-2.5 px-2">
          <Logo />
          <div className="leading-tight">
            <div className="font-heading text-lg font-bold">Thriio</div>
            <div className="text-xs text-inverse/70">{t('app.subtitle')}</div>
          </div>
        </div>
        <nav aria-label="Main">
          <ul className="grid gap-0.5">
            {sections.map((s) => (
              <li key={s}>
                <Link
                  to={sectionPath[s]}
                  activeOptions={{ exact: s === 'overview' }}
                  className="block rounded-md px-3 py-2.5 font-medium text-inverse/75 transition-colors hover:bg-inverse/10 hover:text-inverse"
                  activeProps={{ className: 'bg-accent/20 !text-inverse shadow-[inset_3px_0_0_var(--color-accent)]' }}
                >
                  {t(`nav.${s}`)}
                </Link>
              </li>
            ))}
          </ul>
        </nav>
      </aside>
      <div className="min-w-0">
        <header className="flex items-center justify-end gap-3 border-b border-border bg-surface px-7 py-3">
          <Button variant="ghost" size="sm" onClick={() => void i18n.changeLanguage(i18n.language === 'fr' ? 'en' : 'fr')}>
            {i18n.language === 'fr' ? 'EN' : 'FR'}
          </Button>
          <div className="text-right leading-tight">
            <div className="font-semibold text-heading">{session?.name}</div>
            <div className="text-xs text-muted">{session && t(`roles.${session.role}`)}</div>
          </div>
          <Button size="sm" onClick={() => sessionStore.clear()}>{t('app.signOut')}</Button>
        </header>
        <main className="max-w-7xl p-7"><Outlet /></main>
      </div>
    </div>
  );
}
