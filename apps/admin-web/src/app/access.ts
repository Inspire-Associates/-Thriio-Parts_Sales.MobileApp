import type { Role } from '@/core/auth/session';

export type SectionId =
  | 'overview' | 'sellers' | 'buyers' | 'moderation' | 'orders' | 'catalogue' | 'support'
  | 'payouts' | 'reports' | 'promotions' | 'integrations' | 'settings' | 'audit';

export const ALL_SECTIONS: SectionId[] = [
  'overview', 'sellers', 'buyers', 'moderation', 'orders', 'catalogue', 'support',
  'payouts', 'reports', 'promotions', 'integrations', 'settings', 'audit',
];

// One table. Browser checks are convenience only; the API check is the real one.
export const access: Record<Role, SectionId[]> = {
  super_admin: ALL_SECTIONS,
  operations: ['overview', 'buyers', 'orders', 'support', 'payouts'],
  trust_safety: ['overview', 'sellers', 'buyers', 'moderation', 'support'],
  finance: ['overview', 'orders', 'payouts', 'reports', 'promotions'],
  catalogue: ['overview', 'moderation', 'catalogue', 'support'],
};

export const canAccess = (role: Role | undefined, section: SectionId) =>
  !!role && access[role].includes(section);
