import { useSyncExternalStore } from 'react';

export type Role = 'super_admin' | 'operations' | 'trust_safety' | 'finance' | 'catalogue';

export type Session = {
  userId: string;
  name: string;
  email: string;
  role: Role;
  accessToken: string;
  /** When the token stops working (ms since epoch). */
  expiresAt: number;
} | null;

// The session survives a page reload in this tab (sessionStorage) and ends
// when the tab closes, unless "Remember me" was ticked: then it is kept in
// localStorage and survives closing the browser. Either way it ends when the
// token expires; the API's 401 clears it early.
const KEY = 'thriio-admin-session';

function read(storage: Storage): Session {
  const raw = storage.getItem(KEY);
  if (!raw) return null;
  const saved = JSON.parse(raw) as NonNullable<Session>;
  if (!saved.accessToken || Date.now() >= saved.expiresAt) {
    storage.removeItem(KEY);
    return null;
  }
  return saved;
}

function load(): Session {
  try {
    return read(sessionStorage) ?? read(localStorage);
  } catch {
    return null;
  }
}

let session: Session = load();
const listeners = new Set<() => void>();
const emit = () => listeners.forEach((l) => l());

function save(next: Session, remember = false) {
  session = next;
  try {
    sessionStorage.removeItem(KEY);
    localStorage.removeItem(KEY);
    if (next) (remember ? localStorage : sessionStorage).setItem(KEY, JSON.stringify(next));
  } catch {
    // Storage unavailable (private mode): the session lasts until reload.
  }
  emit();
}

export const sessionStore = {
  // A plain read: expired sessions read as signed out (cleared on the next save or reload).
  get: () => (session && Date.now() < session.expiresAt ? session : null),
  /** [remember]: keep it after the browser closes ("Remember me"). */
  set(next: Session, options?: { remember?: boolean }) { save(next, options?.remember); },
  clear() { save(null); },
  subscribe(l: () => void) { listeners.add(l); return () => { listeners.delete(l); }; },
};

export const useSession = () => useSyncExternalStore(sessionStore.subscribe, sessionStore.get);
