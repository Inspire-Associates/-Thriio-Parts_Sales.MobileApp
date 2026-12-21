/** Joins class names, skipping empty ones: cn('a', busy && 'b'). */
export const cn = (...classes: (string | false | null | undefined)[]) => classes.filter(Boolean).join(' ');
