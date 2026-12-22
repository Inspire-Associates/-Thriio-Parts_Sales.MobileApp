import { useState, type FormEvent } from 'react';
import { useNavigate } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { ApiError } from '@/core/api/client';
import { sessionStore } from '@/core/auth/session';
import { Alert } from '@/shared/components/feedback/Alert';
import { LanguageSelector } from '@/shared/components/LanguageSelector';
import { Button } from '@/shared/components/ui/Button';
import { Card } from '@/shared/components/ui/Card';
import { Field, Input } from '@/shared/components/ui/Input';
import { authApi } from '../data/auth.api';

/** Email and password. Admin accounts are made with the API's scripts/create-admin.mjs. */
export function SignInPage() {
  const { t, i18n } = useTranslation();
  const navigate = useNavigate();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function submit(e: FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      const { accessToken, admin } = await authApi.login(email.trim(), password);
      sessionStore.set({ userId: admin.id, name: admin.name, email: admin.email, role: admin.role, accessToken });
      void navigate({ to: '/' });
    } catch (err) {
      const code = err instanceof ApiError ? err.code : 'UNKNOWN';
      setError(i18n.exists(`auth.errors.${code}`) ? t(`auth.errors.${code}`) : t('common.error'));
    } finally {
      setBusy(false);
    }
  }

  return (
    // The mobile splash: navy with the purple and teal waves.
    <div className="relative grid min-h-dvh place-items-center overflow-hidden bg-primary px-4 pt-20 pb-8 sm:p-6">
      <div className="pointer-events-none absolute -top-40 -left-40 size-[520px] rounded-full bg-wave-purple/70 blur-3xl" />
      <div className="pointer-events-none absolute -right-40 -bottom-48 size-[560px] rounded-full bg-wave-teal/80 blur-3xl" />
      {/* Top right, as on the mobile sign-in screens. */}
      <div className="absolute top-4 right-4 sm:top-6 sm:right-6"><LanguageSelector /></div>

      <Card className="relative grid w-full max-w-sm gap-5 p-6 sm:p-8">
        <form onSubmit={submit} className="grid gap-5">
          <div className="flex items-center gap-3">
            <span className="grid size-10 place-items-center rounded-lg bg-accent font-heading text-lg font-extrabold text-inverse">T</span>
            <div>
              <h1 className="text-page">{t('auth.title')}</h1>
              <p className="text-supporting text-muted">{t('auth.subtitle')}</p>
            </div>
          </div>
          {error && <Alert tone="error">{error}</Alert>}
          <Field label={t('auth.email')}>
            <Input type="email" autoComplete="username" required value={email} onChange={(e) => setEmail(e.target.value)} />
          </Field>
          <Field label={t('auth.password')}>
            <Input type="password" autoComplete="current-password" required value={password} onChange={(e) => setPassword(e.target.value)} />
          </Field>
          <Button type="submit" variant="primary" size="lg" disabled={busy}>
            {busy ? t('common.working') : t('auth.submit')}
          </Button>
        </form>
      </Card>
    </div>
  );
}
