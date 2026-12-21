import type { InputHTMLAttributes, ReactNode, TextareaHTMLAttributes } from 'react';
import { cn } from './cn';

// Like the mobile fields (AppTheme.inputDecorationTheme): white, 12px radius, border, purple when focused.
const field =
  'w-full rounded-lg border border-border bg-surface px-3.5 text-sm text-ink placeholder:text-muted ' +
  'focus:border-secondary focus:outline-none focus:ring-2 focus:ring-secondary/25';

export function Input({ className, ...props }: InputHTMLAttributes<HTMLInputElement>) {
  return <input className={cn(field, 'h-10', className)} {...props} />;
}

export function Textarea({ className, ...props }: TextareaHTMLAttributes<HTMLTextAreaElement>) {
  return <textarea className={cn(field, 'min-h-28 resize-y py-2.5', className)} {...props} />;
}

export function Field({ label, hint, children }: { label: string; hint?: ReactNode; children: ReactNode }) {
  return (
    <label className="grid gap-1.5">
      <span className="text-sm font-semibold text-heading">{label}</span>
      {children}
      {hint && <span className="text-xs text-muted">{hint}</span>}
    </label>
  );
}
