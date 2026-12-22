import { Link } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { access, type SectionId } from '@/app/access';
import { useSession } from '@/core/auth/session';

const sectionPath: Record<SectionId, string> = {
  overview: '/', sellers: '/sellers', buyers: '/buyers', moderation: '/moderation', orders: '/orders',
  catalogue: '/catalogue', support: '/support', payouts: '/payouts', reports: '/reports',
  promotions: '/promotions', integrations: '/integrations', settings: '/settings', audit: '/audit',
};

export function Logo() {
  return <span className="grid size-8 shrink-0 place-items-center rounded-md bg-accent font-heading text-base font-extrabold text-inverse">T</span>;
}

export function Brand() {
  const { t } = useTranslation();
  return (
    <div className="flex items-center gap-2.5">
      <Logo />
      <div className="leading-tight">
        <div className="font-heading text-lg font-bold">Thriio</div>
        <div className="text-xs text-inverse/70">{t('app.subtitle')}</div>
      </div>
    </div>
  );
}

/** The navy menu: fixed on the left on large screens, a drawer on smaller ones. */
export function Sidebar({ onNavigate }: { onNavigate?: () => void }) {
  const { t } = useTranslation();
  const session = useSession();
  const sections = session ? access[session.role] : [];
  return (
    <nav aria-label={t('app.mainNav')} className="min-h-0 flex-1 overflow-y-auto">
      <ul className="grid gap-0.5">
        {sections.map((s) => (
          <li key={s}>
            <Link
              to={sectionPath[s]}
              onClick={onNavigate}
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
  );
}
