import { useEffect, type ReactNode } from 'react';
import { cn } from '../ui/cn';

/** A dialog over a navy backdrop. Escape and a click outside close it unless [locked]. */
export function Modal(props: {
  open: boolean;
  title: ReactNode;
  subtitle?: ReactNode;
  actions?: ReactNode;
  footer?: ReactNode;
  wide?: boolean;
  locked?: boolean;
  onClose: () => void;
  children?: ReactNode;
}) {
  const { open, locked, onClose } = props;
  useEffect(() => {
    if (!open || locked) return;
    const onKey = (e: KeyboardEvent) => e.key === 'Escape' && onClose();
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [open, locked, onClose]);

  if (!open) return null;
  return (
    <div className="fixed inset-0 z-50 grid items-end justify-items-center bg-dark-navy/45 sm:place-items-center sm:p-6" onClick={locked ? undefined : onClose}>
      <div
        role="dialog"
        aria-modal="true"
        className={cn(
          'flex max-h-[92dvh] w-full flex-col rounded-t-2xl bg-surface shadow-modal sm:max-h-full sm:rounded-xl',
          props.wide ? 'h-[92dvh] sm:h-[88vh] sm:max-w-5xl' : 'sm:max-w-lg',
        )}
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex flex-wrap items-start justify-between gap-3 px-4 pt-5 sm:px-6">
          <div className="min-w-0">
            <h2 className="text-section break-words">{props.title}</h2>
            {props.subtitle && <div className="mt-0.5 truncate text-supporting text-muted">{props.subtitle}</div>}
          </div>
          {props.actions && <div className="flex gap-2">{props.actions}</div>}
        </div>
        {props.children && <div className="flex-1 overflow-auto px-4 py-4 sm:px-6">{props.children}</div>}
        {props.footer && <div className="flex flex-col-reverse gap-2 px-4 pt-1 pb-[max(1.25rem,env(safe-area-inset-bottom))] sm:flex-row sm:justify-end sm:px-6 sm:pb-5 [&>button]:w-full sm:[&>button]:w-auto">{props.footer}</div>}
      </div>
    </div>
  );
}
