import { cn } from './cn';

export type Tone = 'neutral' | 'info' | 'good' | 'warn' | 'bad';

const tones: Record<Tone, string> = {
  neutral: 'bg-background text-muted ring-border',
  info: 'bg-info/10 text-info ring-info/20',
  good: 'bg-success/10 text-success ring-success/20',
  warn: 'bg-warning/10 text-warning ring-warning/25',
  bad: 'bg-error/10 text-error ring-error/20',
};

export function Badge({ label, tone = 'neutral' }: { label: string; tone?: Tone }) {
  return (
    <span className={cn('inline-flex items-center gap-1.5 whitespace-nowrap rounded-full px-2.5 py-0.5 text-xs font-semibold ring-1 ring-inset', tones[tone])}>
      <span className="size-1.5 rounded-full bg-current" aria-hidden />
      {label}
    </span>
  );
}
