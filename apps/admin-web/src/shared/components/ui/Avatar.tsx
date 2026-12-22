import { cn } from './cn';

/** Initials of a name: "Jane Martin" -> "JM". */
export const initials = (name: string) =>
  name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map((part) => part[0]!.toUpperCase())
    .join('') || '?';

/** A round badge with the person's initials, in the brand purple. */
export function Avatar({ name, className }: { name: string; className?: string }) {
  return (
    <span
      aria-hidden="true"
      className={cn('grid size-9 shrink-0 place-items-center rounded-full bg-lavender font-heading text-sm font-bold text-dark-purple', className)}
    >
      {initials(name)}
    </span>
  );
}
