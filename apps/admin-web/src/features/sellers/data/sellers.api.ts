import { api } from '@/core/api/client';
import type { SellerDto } from './sellers.mapper';

export const sellersApi = {
  list: (status?: string) => api<{ items: SellerDto[] }>(`/sellers${status ? `?status=${status}` : ''}`),
  approve: (id: string) => api<void>(`/sellers/${id}/approve`, { method: 'POST' }),
  suspend: (id: string, reason: string) =>
    api<void>(`/sellers/${id}/suspend`, { method: 'POST', body: JSON.stringify({ reason }) }),
};
