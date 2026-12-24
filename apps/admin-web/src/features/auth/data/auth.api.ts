import { postJson } from '@/core/api/client';
import type { Role } from '@/core/auth/session';

export type AdminSession = {
  accessToken: string;
  expiresIn: number;
  admin: { id: string; email: string; name: string; role: Role };
};

export const authApi = {
  login: (email: string, password: string) =>
    postJson<AdminSession>('/admin/auth/login', { email, password }),
  /** Always succeeds for a valid email, whether or not it is an admin's. */
  forgotPassword: (email: string, locale: 'fr' | 'en') =>
    postJson<void>('/admin/auth/forgot-password', { email, locale }),
  /** `token` comes from the emailed link. */
  resetPassword: (token: string, newPassword: string) =>
    postJson<void>('/admin/auth/reset-password', { token, newPassword }),
};
