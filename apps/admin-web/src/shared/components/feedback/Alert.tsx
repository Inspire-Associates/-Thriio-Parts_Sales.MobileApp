import type { ReactNode } from 'react';
import { cn } from '../ui/cn';

const tones = {
  error: 'border-error/25 bg-error/5 text-error',
  warning: 'border-warning/30 bg-warning/10 text-[#92400e]',
  success: 'border-success/25 bg-success/10 text-[#166534]',
  info: 'border-info/25 bg-info/5 text-info',
};

export function Alert({ tone, children }: { tone: keyof typeof tones; children: ReactNode }) {
  return (
    <div role={tone === 'error' ? 'alert' : undefined} className={cn('rounded-lg border px-4 py-3 text-sm', tones[tone])}>
      {children}
    </div>
  );
}
