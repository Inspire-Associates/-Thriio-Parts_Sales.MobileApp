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
};
