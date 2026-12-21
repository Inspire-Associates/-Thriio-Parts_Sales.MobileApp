import { env } from '@/core/config/env';
import { sessionStore } from '@/core/auth/session';

export class ApiError extends Error {
  constructor(public status: number, public code: string, message: string, public requestId?: string) {
    super(message);
  }
}

// Temporary thin wrapper. Replaced by packages/api-contract/ts_client once openapi.yaml exists.
export async function api<T>(path: string, init: RequestInit = {}): Promise<T> {
  const token = sessionStore.get()?.accessToken;
  const res = await fetch(env.apiUrl + path, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...init.headers,
    },
  });
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    if (res.status === 401) sessionStore.clear();
    throw new ApiError(res.status, body.code ?? 'unknown', body.message ?? res.statusText, body.requestId);
  }
  return res.json() as Promise<T>;
}
