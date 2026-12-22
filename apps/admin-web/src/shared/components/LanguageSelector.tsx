import { useCallback, useRef, useState } from 'react';
import { useTranslation } from 'react-i18next';
import { changeLanguage, LANGUAGES, type Language } from '@/core/i18n';
import { useDismiss } from '@/shared/hooks/useDismiss';
import { cn } from './ui/cn';

/**
 * The mobile app's language pill (shared/widgets/localization/language_selector.dart):
 * globe, language code and arrow in a white pill (no arrow on phones, like its compact form); a menu with flags, the current
 * language in bold with a teal check.
 */
export function LanguageSelector() {
  const { t, i18n } = useTranslation();
  const [open, setOpen] = useState(false);
  const root = useRef<HTMLDivElement>(null);
  const current = i18n.resolvedLanguage ?? i18n.language;

  const close = useCallback(() => setOpen(false), []);
  useDismiss(root, open, close);

  function pick(code: Language) {
    setOpen(false);
    void changeLanguage(code);
  }

  return (
    <div ref={root} className="relative">
      <button
        type="button"
        title={t('common.selectLanguage')}
        aria-label={t('common.selectLanguage')}
        aria-haspopup="menu"
        aria-expanded={open}
        onClick={() => setOpen((o) => !o)}
        className="inline-flex h-10 items-center gap-2 rounded-full border-[1.4px] border-border bg-surface px-2.5 text-primary sm:px-3.5 shadow-[0_3px_8px_rgb(2_36_87/0.05)] transition-colors hover:bg-background"
      >
        <GlobeIcon />
        <span className="text-sm font-extrabold">{current.toUpperCase()}</span>
        <ChevronIcon className={cn('hidden transition-transform sm:block', open && 'rotate-180')} />
      </button>

      {open && (
        <ul
          role="menu"
          className="absolute right-0 z-50 mt-2 min-w-48 overflow-hidden rounded-xl bg-surface py-1.5 shadow-[0_8px_24px_rgb(2_36_87/0.16)]"
        >
          {LANGUAGES.map((l) => {
            const selected = l.code === current;
            return (
              <li key={l.code} role="none">
                <button
                  type="button"
                  role="menuitemradio"
                  aria-checked={selected}
                  lang={l.code}
                  onClick={() => pick(l.code)}
                  className="flex w-full items-center gap-3 px-4 py-2.5 text-left text-primary hover:bg-background"
                >
                  <Flag code={l.code} />
                  <span className={cn('flex-1', selected ? 'font-bold' : 'font-medium')}>{l.name}</span>
                  {selected && <CheckIcon />}
                </button>
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}

// Drawn flags: Windows shows emoji flags as two letters.
function Flag({ code }: { code: Language }) {
  return (
    <svg viewBox="0 0 30 20" className="h-4 w-6 shrink-0 overflow-hidden rounded-[3px] shadow-[0_0_0_1px_rgb(2_36_87/0.12)]" aria-hidden="true">
      {code === 'fr' ? (
        <>
          <rect width="10" height="20" fill="#002395" />
          <rect x="10" width="10" height="20" fill="#fff" />
          <rect x="20" width="10" height="20" fill="#ED2939" />
        </>
      ) : (
        <>
          <clipPath id="flag-uk"><rect width="30" height="20" /></clipPath>
          <g clipPath="url(#flag-uk)">
            <rect width="30" height="20" fill="#012169" />
            <path d="M0 0l30 20M30 0L0 20" stroke="#fff" strokeWidth="4" />
            <path d="M0 0l30 20M30 0L0 20" stroke="#C8102E" strokeWidth="1.6" />
            <path d="M15 0v20M0 10h30" stroke="#fff" strokeWidth="6" />
            <path d="M15 0v20M0 10h30" stroke="#C8102E" strokeWidth="3.6" />
          </g>
        </>
      )}
    </svg>
  );
}

// Material icons used by the mobile selector: language, keyboard_arrow_down, check_circle (rounded).
function GlobeIcon() {
  return (
    <svg viewBox="0 0 24 24" className="size-5.5" fill="currentColor" aria-hidden="true">
      <path d="M11.99 2C6.47 2 2 6.48 2 12s4.47 10 9.99 10C17.52 22 22 17.52 22 12S17.52 2 11.99 2zm6.93 6h-2.95a15.65 15.65 0 0 0-1.38-3.56A8.03 8.03 0 0 1 18.92 8zM12 4.04c.83 1.2 1.48 2.53 1.91 3.96h-3.82c.43-1.43 1.08-2.76 1.91-3.96zM4.26 14C4.1 13.36 4 12.69 4 12s.1-1.36.26-2h3.38c-.08.66-.14 1.32-.14 2s.06 1.34.14 2H4.26zm.82 2h2.95c.32 1.25.78 2.45 1.38 3.56A7.99 7.99 0 0 1 5.08 16zm2.95-8H5.08a7.99 7.99 0 0 1 4.33-3.56A15.65 15.65 0 0 0 8.03 8zM12 19.96c-.83-1.2-1.48-2.53-1.91-3.96h3.82c-.43 1.43-1.08 2.76-1.91 3.96zM14.34 14H9.66c-.09-.66-.16-1.32-.16-2s.07-1.35.16-2h4.68c.09.65.16 1.32.16 2s-.07 1.34-.16 2zm.25 5.56c.6-1.11 1.06-2.31 1.38-3.56h2.95a8.03 8.03 0 0 1-4.33 3.56zM16.36 14c.08-.66.14-1.32.14-2s-.06-1.34-.14-2h3.38c.16.64.26 1.31.26 2s-.1 1.36-.26 2h-3.38z" />
    </svg>
  );
}

function ChevronIcon({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 24 24" className={cn('size-5', className)} fill="currentColor" aria-hidden="true">
      <path d="M8.12 9.29 12 13.17l3.88-3.88a1 1 0 1 1 1.41 1.41l-4.59 4.59a1 1 0 0 1-1.41 0L6.7 10.7a1 1 0 0 1 1.42-1.41z" />
    </svg>
  );
}

function CheckIcon() {
  return (
    <svg viewBox="0 0 24 24" className="size-5 text-accent" fill="currentColor" aria-hidden="true">
      <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zM9.29 16.29 5.7 12.7a1 1 0 0 1 1.41-1.41L10 14.17l6.88-6.88a1 1 0 0 1 1.41 1.41l-7.59 7.59a1 1 0 0 1-1.41 0z" />
    </svg>
  );
}
