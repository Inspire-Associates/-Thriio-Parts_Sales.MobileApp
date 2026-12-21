const tone = { neutral: '#64748b', good: '#15803d', warn: '#b45309', bad: '#b91c1c' } as const;

export function StatusBadge({ label, tone: t = 'neutral' }: { label: string; tone?: keyof typeof tone }) {
  return (
    <span style={{ color: tone[t], border: `1px solid ${tone[t]}`, borderRadius: 999, padding: '2px 10px', fontSize: 12 }}>
      {label}
    </span>
  );
}
