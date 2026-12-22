import { useTranslation } from 'react-i18next';
import { LanguageSelector } from '@/shared/components/LanguageSelector';
import { AdminProfileMenu } from './AdminProfileMenu';
import { Logo } from './Sidebar';

/** Menu button and logo on small screens; language and the admin's menu on the right. */
export function TopBar({ menuOpen, onMenu }: { menuOpen: boolean; onMenu: () => void }) {
  const { t } = useTranslation();
  return (
    <header className="sticky top-0 z-30 flex items-center gap-2 border-b border-border bg-surface/95 px-3 py-2.5 backdrop-blur sm:gap-3 sm:px-5 lg:px-7">
      <button
        type="button"
        onClick={onMenu}
        aria-label={t('app.openMenu')}
        aria-expanded={menuOpen}
        aria-controls="app-drawer"
        className="grid size-10 place-items-center rounded-lg text-heading transition-colors hover:bg-background lg:hidden"
      >
        <svg viewBox="0 0 24 24" className="size-6" fill="currentColor" aria-hidden="true">
          <path d="M4 18h16a1 1 0 1 0 0-2H4a1 1 0 1 0 0 2zm0-5h16a1 1 0 1 0 0-2H4a1 1 0 1 0 0 2zM3 7a1 1 0 0 0 1 1h16a1 1 0 1 0 0-2H4a1 1 0 0 0-1 1z" />
        </svg>
      </button>
      <div className="flex items-center gap-2 lg:hidden">
        <Logo />
        <span className="hidden font-heading text-lg font-bold text-heading min-[400px]:inline">Thriio</span>
      </div>

      <div className="ml-auto flex items-center gap-2 sm:gap-3">
        <LanguageSelector />
        <AdminProfileMenu />
      </div>
    </header>
  );
}
