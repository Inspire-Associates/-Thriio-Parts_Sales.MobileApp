import { cn } from './cn';

export function Tabs<T extends string>(props: {
  tabs: { id: T; label: string; count?: number }[];
  value: T;
  onChange: (id: T) => void;
}) {
  return (
    <div role="tablist" className="-mx-4 mb-4 flex gap-1 overflow-x-auto border-b border-border px-4 [scrollbar-width:none] sm:mx-0 sm:px-0">
      {props.tabs.map((tab) => {
        const selected = tab.id === props.value;
        return (
          <button
            key={tab.id}
            role="tab"
            aria-selected={selected}
            onClick={() => props.onChange(tab.id)}
            className={cn(
              '-mb-px flex shrink-0 items-center gap-2 border-b-2 px-3 py-2.5 text-sm font-semibold whitespace-nowrap transition-colors sm:px-3.5',
              selected ? 'border-accent text-heading' : 'border-transparent text-muted hover:text-heading',
            )}
          >
            {tab.label}
            {tab.count !== undefined && (
              <span className={cn('rounded-full px-2 py-px text-xs', selected ? 'bg-mint text-dark-teal' : 'bg-background text-muted')}>
                {tab.count}
              </span>
            )}
          </button>
        );
      })}
    </div>
  );
}
