import { useState } from 'react';
import { useNavigate } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { sessionStore, type Role } from '@/core/auth/session';
import { access } from '@/app/access';

// DEV STUB: replace with login + 2-step code once the identity module exists.
export function SignInPage() {
  const { t } = useTranslation();
  const navigate = useNavigate();
  const [role, setRole] = useState<Role>('super_admin');
  return (
    <form
      style={{ maxWidth: 320, margin: '10vh auto', display: 'grid', gap: 12 }}
      onSubmit={(e) => {
        e.preventDefault();
        sessionStore.set({ userId: 'dev', name: 'Dev user', role, accessToken: 'dev' });
        void navigate({ to: '/' });
      }}
    >
      <h1>{t('auth.title')}</h1>
      <label>
        {t('auth.role')}
        <select value={role} onChange={(e) => setRole(e.target.value as Role)}>
          {(Object.keys(access) as Role[]).map((r) => <option key={r}>{r}</option>)}
        </select>
      </label>
      <button type="submit">{t('auth.submit')}</button>
    </form>
  );
}
