import { useSyncExternalStore } from 'react';

export type Role = 'super_admin' | 'operations' | 'trust_safety' | 'finance' | 'catalogue';

export type Session = { userId: string; name: string; role: Role; accessToken: string } | null;

// Minimal store. Tokens stay in memory only.
let session: Session = null;
const listeners = new Set<() => void>();
const emit = () => listeners.forEach((l) => l());

export const sessionStore = {
  get: () => session,
  set(next: Session) { session = next; emit(); },
  clear() { session = null; emit(); },
  subscribe(l: () => void) { listeners.add(l); return () => { listeners.delete(l); }; },
};

export const useSession = () => useSyncExternalStore(sessionStore.subscribe, sessionStore.get);
