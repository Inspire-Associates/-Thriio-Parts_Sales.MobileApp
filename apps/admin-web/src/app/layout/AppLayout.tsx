import { Link, Outlet } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { access, type SectionId } from '@/app/access';
import { sessionStore, useSession } from '@/core/auth/session';

const sectionPath: Record<SectionId, string> = {
  overview: '/', sellers: '/sellers', buyers: '/buyers', moderation: '/moderation', orders: '/orders',
  catalogue: '/catalogue', support: '/support', payouts: '/payouts', reports: '/reports',
  promotions: '/promotions', integrations: '/integrations', settings: '/settings', audit: '/audit',
};

export function AppLayout() {
  const { t, i18n } = useTranslation();
  const session = useSession();
  const sections = session ? access[session.role] : [];
  return (
    <div style={{ display: 'grid', gridTemplateColumns: '240px 1fr', minHeight: '100vh' }}>
      <nav aria-label="Main" style={{ padding: 16, borderRight: '1px solid #ddd' }}>
        <strong>{t('app.title')}</strong>
        <ul style={{ listStyle: 'none', padding: 0 }}>
          {sections.map((s) => (
            <li key={s}><Link to={sectionPath[s]}>{t(`nav.${s}`)}</Link></li>
          ))}
        </ul>
      </nav>
      <div>
        <header style={{ display: 'flex', gap: 12, justifyContent: 'flex-end', padding: 12, borderBottom: '1px solid #ddd' }}>
          <button onClick={() => void i18n.changeLanguage(i18n.language === 'fr' ? 'en' : 'fr')}>{i18n.language.toUpperCase()}</button>
          <span>{session?.name}</span>
          <button onClick={() => sessionStore.clear()}>{t('app.signOut')}</button>
        </header>
        <main style={{ padding: 24 }}><Outlet /></main>
      </div>
    </div>
  );
}
