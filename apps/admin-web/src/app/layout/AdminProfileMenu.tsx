import { useCallback, useRef, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { sessionStore, useSession } from '@/core/auth/session';
import { useDismiss } from '@/shared/hooks/useDismiss';
import { Avatar } from '@/shared/components/ui/Avatar';
import { cn } from '@/shared/components/ui/cn';

/** The signed-in admin in the top bar. A click opens their details and Sign out. */
export function AdminProfileMenu() {
  const { t } = useTranslation();
  const session = useSession();
  const [open, setOpen] = useState(false);
  const root = useRef<HTMLDivElement>(null);
  const close = useCallback(() => setOpen(false), []);
  useDismiss(root, open, close);

  if (!session) return null;
  const role = t(`roles.${session.role}`);

  return (
    <div ref={root} className="relative">
      <button
        type="button"
        aria-haspopup="menu"
        aria-expanded={open}
        aria-label={t('app.profileMenu', { name: session.name })}
        onClick={() => setOpen((o) => !o)}
        className={cn(
          'flex items-center gap-2.5 rounded-full p-0.5 transition-colors hover:bg-background sm:rounded-xl sm:py-1 sm:pr-2 sm:pl-1',
          open && 'bg-background',
        )}
      >
        <Avatar name={session.name} />
        <span className="hidden max-w-44 text-left leading-tight md:block">
          <span className="block truncate font-semibold text-heading">{session.name}</span>
          <span className="block truncate text-xs text-muted">{role}</span>
        </span>
        <svg viewBox="0 0 24 24" className={cn('hidden size-5 text-muted transition-transform md:block', open && 'rotate-180')} fill="currentColor" aria-hidden="true">
          <path d="M8.12 9.29 12 13.17l3.88-3.88a1 1 0 1 1 1.41 1.41l-4.59 4.59a1 1 0 0 1-1.41 0L6.7 10.7a1 1 0 0 1 1.42-1.41z" />
        </svg>
      </button>

      {open && (
        <div
          role="menu"
          className="absolute right-0 z-50 mt-2 w-[min(18rem,calc(100vw-2rem))] overflow-hidden rounded-xl border border-border bg-surface shadow-[0_8px_24px_rgb(2_36_87/0.16)]"
        >
          <div className="flex items-center gap-3 px-4 py-4">
            <Avatar name={session.name} className="size-11 text-base" />
            <div className="min-w-0 leading-tight">
              <div className="truncate font-semibold text-heading">{session.name}</div>
              <div className="truncate text-xs text-muted">{session.email}</div>
              <span className="mt-1.5 inline-block rounded-full bg-mint px-2 py-px text-xs font-semibold text-dark-teal">{role}</span>
            </div>
          </div>
          <div className="border-t border-border p-1.5">
            <button
              type="button"
              role="menuitem"
              onClick={() => { setOpen(false); sessionStore.clear(); }}
              className="flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-left font-semibold text-error transition-colors hover:bg-error/5"
            >
              {/* Material "logout" (rounded) */}
              <svg viewBox="0 0 24 24" className="size-5" fill="currentColor" aria-hidden="true">
                <path d="M5 5h6a1 1 0 1 0 0-2H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h6a1 1 0 1 0 0-2H5V5zm15.65 6.65-2.79-2.79a.5.5 0 0 0-.86.35V11h-7a1 1 0 1 0 0 2h7v1.79a.5.5 0 0 0 .85.35l2.79-2.79a.5.5 0 0 0 .01-.7z" />
              </svg>
              {t('app.signOut')}
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
