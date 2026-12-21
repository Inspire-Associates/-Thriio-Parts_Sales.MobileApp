import type { ButtonHTMLAttributes } from 'react';
import { cn } from './cn';

export type ButtonVariant = 'primary' | 'navy' | 'outline' | 'success' | 'danger' | 'destructive' | 'ghost';

const variants: Record<ButtonVariant, string> = {
  // The mobile app's main button (AppTheme.elevatedButtonTheme): dark teal, white text.
  primary: 'bg-dark-teal text-inverse hover:bg-dark-teal/90',
  navy: 'bg-primary text-inverse hover:bg-dark-navy',
  outline: 'border border-border bg-surface text-heading hover:bg-background',
  success: 'bg-success text-inverse hover:bg-success/90',
  // Outline red for actions in a page; filled red for the final click in a dialog.
  danger: 'border border-error/30 bg-surface text-error hover:bg-error/5',
  destructive: 'bg-error text-inverse hover:bg-error/90',
  ghost: 'text-heading hover:bg-background',
};

const sizes = {
  sm: 'h-8 px-3 text-supporting',
  md: 'h-10 px-4 text-sm',
  lg: 'h-12 px-6 text-base', // the mobile button height (48)
};

export const buttonClass = (variant: ButtonVariant = 'outline', size: keyof typeof sizes = 'md', extra?: string) =>
  cn(
    'inline-flex shrink-0 items-center justify-center gap-1.5 rounded-lg font-semibold whitespace-nowrap transition-colors',
    'disabled:cursor-not-allowed disabled:opacity-50',
    variants[variant],
    sizes[size],
    extra,
  );

export function Button({
  variant,
  size,
  className,
  type = 'button',
  ...props
}: ButtonHTMLAttributes<HTMLButtonElement> & { variant?: ButtonVariant; size?: keyof typeof sizes }) {
  return <button type={type} className={buttonClass(variant, size, className)} {...props} />;
}
