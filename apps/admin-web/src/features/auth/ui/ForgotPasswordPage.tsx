import { useState, type FormEvent } from 'react';
import { Link } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { ArrowLeft, Mail, MailCheck, Send } from 'lucide-react';
import { ApiError } from '@/core/api/client';
import { authApi } from '../data/auth.api';
import { AuthLayout, Divider, authStyles } from './AuthLayout';
import { ResetArt } from './ResetArt';

/**
 * "Forgot password?": the API emails a single-use link to /reset-password.
 * The answer is the same for any email, so the page never says whether
 * an admin account exists.
 */
export function ForgotPasswordPage() {
  const { t, i18n } = useTranslation();
  const [email, setEmail] = useState('');
  const [busy, setBusy] = useState(false);
  const [sentTo, setSentTo] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  async function submit(e: FormEvent) {
    e.preventDefault();
    const address = email.trim();
    setBusy(true);
    setError(null);
    try {
      await authApi.forgotPassword(address, i18n.language.startsWith('en') ? 'en' : 'fr');
      setSentTo(address);
    } catch (err) {
      const code = err instanceof ApiError ? err.code : 'UNKNOWN';
      if (code === 'VALIDATION_FAILED') setError(t('auth.forgotPage.invalidEmail'));
      else setError(i18n.exists(`auth.errors.${code}`) ? t(`auth.errors.${code}`) : t('common.error'));
    } finally {
      setBusy(false);
    }
  }

  return (
    <AuthLayout
      heroTitle={t('auth.forgotPage.heroTitle')}
      heroCopy={t('auth.forgotPage.heroCopy')}
      art={<ResetArt label={t('auth.forgotPage.artAlt')} />}
      title={t('auth.forgotPage.title')}
      subtitle={t('auth.forgotPage.subtitle')}
    >
      {sentTo ? (
        <div>
          <p role="status" className={`${authStyles.info} flex gap-3 text-sm`}>
            <MailCheck size={22} className="mt-px shrink-0 text-[#4811d2]" aria-hidden="true" />
            <span>{t('auth.forgotPage.sent', { email: sentTo })}</span>
          </p>
          <button type="button" className={`${authStyles.textLink} mt-4`} onClick={() => setSentTo(null)}>
            {t('auth.forgotPage.sendAgain')}
          </button>
        </div>
      ) : (
        <form onSubmit={submit}>
          <label htmlFor="email" className={authStyles.label}>
            {t('auth.forgotPage.email')}
          </label>
          <div className={authStyles.inputWrap}>
            <Mail className="shrink-0 text-[#656987]" size={23} aria-hidden="true" />
            <input
              id="email"
              type="email"
              placeholder={t('auth.forgotPage.emailPlaceholder')}
              value={email}
              onChange={(e) => {
                setEmail(e.target.value);
                setError(null);
              }}
              autoComplete="username"
              autoFocus
              required
              className={authStyles.input}
            />
          </div>

          <button type="submit" disabled={busy} className={`${authStyles.submit} mt-[30px] short:mt-5`}>
            <Send size={23} strokeWidth={2.4} aria-hidden="true" />
            {busy ? t('common.working') : t('auth.forgotPage.submit')}
          </button>
          {error && (
            <p role="alert" className={authStyles.error}>
              {error}
            </p>
          )}
        </form>
      )}

      <Divider wrap>{t('auth.forgotPage.remember')}</Divider>

      <div className="text-center">
        <Link to="/sign-in" className={`${authStyles.textLink} inline-flex items-center gap-2 text-base`}>
          <ArrowLeft size={20} strokeWidth={2.4} aria-hidden="true" />
          {t('auth.forgotPage.back')}
        </Link>
      </div>
    </AuthLayout>
  );
}
