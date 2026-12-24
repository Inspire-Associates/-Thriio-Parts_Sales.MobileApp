import { Link } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { access, type SectionId } from '@/app/access';
import { useSession } from '@/core/auth/session';
import { ThriioLogo } from '@/shared/components/ThriioLogo';

const sectionPath: Record<SectionId, string> = {
  overview: '/', sellers: '/sellers', buyers: '/buyers', moderation: '/moderation', orders: '/orders',
  catalogue: '/catalogue', support: '/support', payouts: '/payouts', reports: '/reports',
  promotions: '/promotions', integrations: '/integrations', settings: '/settings', audit: '/audit',
};

/** The mobile app's logo. On the navy menu the name is white (darkBackground). */
export function Logo({ darkBackground = false }: { darkBackground?: boolean }) {
  return <ThriioLogo darkBackground={darkBackground} className="h-8" />;
}

export function Brand() {
  const { t } = useTranslation();
  return (
    <div className="grid gap-1 leading-tight">
      <Logo darkBackground />
      <div className="text-xs text-inverse/70">{t('app.subtitle')}</div>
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
