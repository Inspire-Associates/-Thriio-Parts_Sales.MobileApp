import { env } from '@/core/config/env';
import { sessionStore } from '@/core/auth/session';

/** The API's error body is `{ code, message, details }`; the UI maps `code`. */
export class ApiError extends Error {
  constructor(
    public status: number,
    public code: string,
    message: string,
    public details?: unknown,
  ) {
    super(message);
  }
}

async function send(path: string, init: RequestInit = {}) {
  const token = sessionStore.get()?.accessToken;
  let res: Response;
  try {
    res = await fetch(env.apiUrl + path, {
      ...init,
      headers: {
        ...(init.body ? { 'Content-Type': 'application/json' } : {}),
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...init.headers,
      },
    });
  } catch {
    throw new ApiError(0, 'NETWORK', 'The API cannot be reached');
  }
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    // An expired or revoked admin token: back to sign-in.
    if (res.status === 401 && token) sessionStore.clear();
    throw new ApiError(res.status, body.code ?? 'UNKNOWN', body.message ?? res.statusText, body.details);
  }
  return res;
}

// Temporary thin wrapper. Replaced by packages/api-contract/ts_client once openapi.yaml exists.
export async function api<T>(path: string, init: RequestInit = {}): Promise<T> {
  const res = await send(path, init);
  // 204 No Content (forgot / reset password) has no body to parse.
  if (res.status === 204) return undefined as T;
  return res.json() as Promise<T>;
}

/** A private file (seller documents), fetched with the admin's token. */
export async function apiBlob(path: string): Promise<Blob> {
  return (await send(path)).blob();
}

export const postJson = <T>(path: string, body?: unknown) =>
  api<T>(path, { method: 'POST', body: JSON.stringify(body ?? {}) });
