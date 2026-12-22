import { useEffect, useState } from 'react';
import { Outlet, useRouterState } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { cn } from '@/shared/components/ui/cn';
import { Brand, Sidebar } from './Sidebar';
import { TopBar } from './TopBar';

/**
 * Large screens (lg, 1024px and up): the menu stays on the left.
 * Tablets and phones: it slides in from the left behind the menu button.
 */
export function AppLayout() {
  const { t } = useTranslation();
  const [drawer, setDrawer] = useState(false);
  const pathname = useRouterState({ select: (s) => s.location.pathname });

  // Close the drawer after navigating, and on Escape.
  useEffect(() => setDrawer(false), [pathname]);
  useEffect(() => {
    if (!drawer) return;
    const onKey = (e: KeyboardEvent) => e.key === 'Escape' && setDrawer(false);
    const overflow = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    window.addEventListener('keydown', onKey);
    return () => {
      document.body.style.overflow = overflow;
      window.removeEventListener('keydown', onKey);
    };
  }, [drawer]);

  return (
    <div className="min-h-dvh lg:grid lg:grid-cols-[248px_minmax(0,1fr)]">
      <aside className="sticky top-0 hidden h-dvh flex-col gap-6 bg-primary px-3 py-5 text-inverse lg:flex">
        <div className="px-2"><Brand /></div>
        <Sidebar />
      </aside>

      {/* Drawer */}
      <div className={cn('fixed inset-0 z-40 lg:hidden', !drawer && 'pointer-events-none')}>
        <div
          aria-hidden="true"
          className={cn('absolute inset-0 bg-dark-navy/45 transition-opacity duration-200', drawer ? 'opacity-100' : 'opacity-0')}
          onClick={() => setDrawer(false)}
        />
        <aside
          id="app-drawer"
          className={cn(
            'absolute inset-y-0 left-0 flex w-[min(280px,85vw)] flex-col gap-6 bg-primary px-3 py-5 text-inverse shadow-modal transition-[translate,visibility] duration-200 motion-reduce:transition-none',
            drawer ? 'visible translate-x-0' : 'invisible -translate-x-full',
          )}
        >
          <div className="flex items-center justify-between gap-2 px-2">
            <Brand />
            <button
              type="button"
              onClick={() => setDrawer(false)}
              aria-label={t('app.closeMenu')}
              className="grid size-9 place-items-center rounded-lg text-inverse/80 hover:bg-inverse/10 hover:text-inverse"
            >
              <svg viewBox="0 0 24 24" className="size-5" fill="currentColor" aria-hidden="true">
                <path d="M18.3 5.71a1 1 0 0 0-1.41 0L12 10.59 7.11 5.7A1 1 0 0 0 5.7 7.11L10.59 12 5.7 16.89a1 1 0 1 0 1.41 1.41L12 13.41l4.89 4.89a1 1 0 0 0 1.41-1.41L13.41 12l4.89-4.89a1 1 0 0 0 0-1.4z" />
              </svg>
            </button>
          </div>
          <Sidebar onNavigate={() => setDrawer(false)} />
        </aside>
      </div>

      <div className="flex min-w-0 flex-col">
        <TopBar menuOpen={drawer} onMenu={() => setDrawer(true)} />
        <main className="mx-auto w-full max-w-7xl flex-1 px-4 py-5 sm:px-6 sm:py-6 lg:px-7 lg:py-7">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
