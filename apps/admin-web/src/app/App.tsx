import { useEffect } from 'react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { RouterProvider } from '@tanstack/react-router';
import '@/core/i18n';
import { router } from '@/app/router';
import { sessionStore } from '@/core/auth/session';

const queryClient = new QueryClient({ defaultOptions: { queries: { retry: 1, staleTime: 30_000 } } });

export function App() {
  // When the session ends (Sign out, or a 401 from the API), run the route guards
  // again: they send the admin to /sign-in. Then drop the data that admin had loaded.
  useEffect(
    () =>
      sessionStore.subscribe(() => {
        if (sessionStore.get()) return;
        void router.invalidate().then(() => queryClient.clear());
      }),
    [],
  );

  return (
    <QueryClientProvider client={queryClient}>
      <RouterProvider router={router} />
    </QueryClientProvider>
  );
}
