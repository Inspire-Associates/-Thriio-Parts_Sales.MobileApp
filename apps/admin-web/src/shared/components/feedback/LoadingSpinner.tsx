export function LoadingSpinner({ block = false }: { block?: boolean }) {
  const spinner = <span role="status" aria-label="Loading" className="block size-6 animate-spin rounded-full border-3 border-border border-t-accent" />;
  return block ? <div className="grid place-items-center p-12">{spinner}</div> : spinner;
}
