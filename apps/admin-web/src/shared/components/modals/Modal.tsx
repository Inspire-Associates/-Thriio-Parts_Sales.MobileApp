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
    <div className="fixed inset-0 z-50 grid place-items-center bg-dark-navy/45 p-6" onClick={locked ? undefined : onClose}>
      <div
        role="dialog"
        aria-modal="true"
        className={cn(
          'flex max-h-full w-full flex-col rounded-xl bg-surface shadow-modal',
          props.wide ? 'h-[88vh] max-w-5xl' : 'max-w-lg',
        )}
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-start justify-between gap-3 px-6 pt-5">
          <div>
            <h2 className="text-section">{props.title}</h2>
            {props.subtitle && <div className="mt-0.5 text-supporting text-muted">{props.subtitle}</div>}
          </div>
          {props.actions && <div className="flex gap-2">{props.actions}</div>}
        </div>
        {props.children && <div className="flex-1 overflow-auto px-6 py-4">{props.children}</div>}
        {props.footer && <div className="flex justify-end gap-2 px-6 pb-5">{props.footer}</div>}
      </div>
    </div>
  );
}
