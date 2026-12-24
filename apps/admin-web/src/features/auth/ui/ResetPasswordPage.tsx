import { useState, type FormEvent } from 'react';
import { Link, useSearch } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import { ArrowLeft, Check, CircleCheck, Eye, EyeOff, KeyRound, LockKeyhole } from 'lucide-react';
import { ApiError } from '@/core/api/client';
import { authApi } from '../data/auth.api';
import { AuthLayout, Divider, authStyles } from './AuthLayout';
import { ResetArt } from './ResetArt';

/** The API's PASSWORD_PATTERN, one check per line so each can be ticked. */
const RULES: { key: string; test: (p: string) => boolean }[] = [
  { key: 'length', test: (p) => p.length >= 8 && p.length <= 128 },
  { key: 'upper', test: (p) => /[A-Z]/.test(p) },
  { key: 'lower', test: (p) => /[a-z]/.test(p) },
  { key: 'digit', test: (p) => /\d/.test(p) },
  { key: 'special', test: (p) => /[^A-Za-z\d\s]/.test(p) },
];

/** Opened from the emailed link: /reset-password?token=... */
export function ResetPasswordPage() {
  const { t, i18n } = useTranslation();
  const { token = '' } = useSearch({ strict: false }) as { token?: string };
  const [password, setPassword] = useState('');
  const [confirm, setConfirm] = useState('');
  const [show, setShow] = useState(false);
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [linkDead, setLinkDead] = useState(!token);

  const allRules = RULES.every((rule) => rule.test(password));
  const mismatch = confirm.length > 0 && confirm !== password;

  async function submit(e: FormEvent) {
    e.preventDefault();
    if (!allRules || confirm !== password) return;
    setBusy(true);
    setError(null);
    try {
      await authApi.resetPassword(token, password);
      setDone(true);
    } catch (err) {
      const code = err instanceof ApiError ? err.code : 'UNKNOWN';
      if (code === 'INVALID_RESET_TOKEN') setLinkDead(true);
      setError(i18n.exists(`auth.errors.${code}`) ? t(`auth.errors.${code}`) : t('common.error'));
    } finally {
      setBusy(false);
    }
  }

  const passwordField = (
    id: string,
    value: string,
    onChange: (next: string) => void,
    placeholder: string,
    Icon: typeof LockKeyhole,
  ) => (
    <div className={authStyles.inputWrap}>
      <Icon className="shrink-0 text-[#656987]" size={23} aria-hidden="true" />
      <input
        id={id}
        type={show ? 'text' : 'password'}
        placeholder={placeholder}
        value={value}
        onChange={(e) => {
          onChange(e.target.value);
          setError(null);
        }}
        autoComplete="new-password"
        required
        className={authStyles.input}
      />
      <button
        type="button"
        onClick={() => setShow(!show)}
        aria-label={show ? t('auth.hidePassword') : t('auth.showPassword')}
        className="grid place-items-center border-0 bg-transparent p-1 text-[#656987]"
      >
        {show ? <EyeOff size={21} /> : <Eye size={21} />}
      </button>
    </div>
  );

  let body;
  if (done) {
    body = (
      <div>
        <p role="status" className={`${authStyles.info} flex gap-3 text-sm`}>
          <CircleCheck size={22} className="mt-px shrink-0 text-[#4811d2]" aria-hidden="true" />
          <span>{t('auth.resetPage.done')}</span>
        </p>
        <Link to="/sign-in" className={`${authStyles.submit} mt-6 no-underline`}>
          {t('auth.resetPage.toSignIn')}
        </Link>
      </div>
    );
  } else if (linkDead) {
    body = (
      <div>
        <p role="alert" className={`${authStyles.error} mt-0`}>
          {error ?? t('auth.resetPage.missingToken')}
        </p>
        <Link to="/forgot-password" className={`${authStyles.submit} mt-6 no-underline`}>
          {t('auth.resetPage.requestNew')}
        </Link>
      </div>
    );
  } else {
    body = (
      <form onSubmit={submit}>
        <label htmlFor="new-password" className={authStyles.label}>
          {t('auth.resetPage.newPassword')}
        </label>
        {passwordField('new-password', password, setPassword, t('auth.resetPage.newPasswordPlaceholder'), LockKeyhole)}

        <p className="mt-3 mb-1.5 text-[13px] font-semibold text-[#4b4d6c]">{t('auth.resetPage.rulesTitle')}</p>
        <ul className="m-0 grid list-none grid-cols-2 gap-x-3 gap-y-1 p-0 text-[13px] max-[390px]:grid-cols-1">
          {RULES.map(({ key, test }) => {
            const ok = test(password);
            return (
              <li key={key} className={`flex items-center gap-1.5 ${ok ? 'text-[#14804a]' : 'text-[#6b6e88]'}`}>
                <Check size={15} strokeWidth={3} aria-hidden="true" className={ok ? 'opacity-100' : 'opacity-30'} />
                {t(`auth.resetPage.rules.${key}`)}
              </li>
            );
          })}
        </ul>

        <label htmlFor="confirm-password" className={`${authStyles.label} mt-[21px] short:mt-4`}>
          {t('auth.resetPage.confirm')}
        </label>
        {passwordField('confirm-password', confirm, setConfirm, t('auth.resetPage.confirmPlaceholder'), KeyRound)}
        {mismatch && <p className="mt-2 mb-0 text-[13px] text-[#a1192c]">{t('auth.resetPage.mismatch')}</p>}

        <button
          type="submit"
          disabled={busy || !allRules || confirm !== password}
          className={`${authStyles.submit} mt-[30px] short:mt-5 disabled:cursor-not-allowed`}
        >
          <KeyRound size={23} strokeWidth={2.4} aria-hidden="true" />
          {busy ? t('common.working') : t('auth.resetPage.submit')}
        </button>
        {error && (
          <p role="alert" className={authStyles.error}>
            {error}
          </p>
        )}
      </form>
    );
  }

  return (
    <AuthLayout
      heroTitle={t('auth.resetPage.heroTitle')}
      heroCopy={t('auth.resetPage.heroCopy')}
      art={<ResetArt label={t('auth.forgotPage.artAlt')} />}
      title={t('auth.resetPage.title')}
      subtitle={t('auth.resetPage.subtitle')}
    >
      {body}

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
