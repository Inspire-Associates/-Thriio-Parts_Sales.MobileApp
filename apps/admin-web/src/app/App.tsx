import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { RouterProvider } from '@tanstack/react-router';
import '@/core/i18n';
import { router } from '@/app/router';
import { useSession } from '@/core/auth/session';

const queryClient = new QueryClient({ defaultOptions: { queries: { retry: 1, staleTime: 30_000 } } });

export function App() {
  // Remount the router when the session changes so route guards run again after sign-in or sign-out.
  const session = useSession();
  return (
    <QueryClientProvider client={queryClient}>
      <RouterProvider router={router} key={session ? 'in' : 'out'} />
    </QueryClientProvider>
  );
}
