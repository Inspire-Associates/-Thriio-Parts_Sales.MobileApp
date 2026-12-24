import { useState, type FormEvent } from 'react';
import { Link, useNavigate } from '@tanstack/react-router';
import { useTranslation } from 'react-i18next';
import {
  ArrowRightToLine,
  Box,
  ChartNoAxesColumnIncreasing,
  Eye,
  EyeOff,
  Layers3,
  LockKeyhole,
  Mail,
  ShieldCheck,
  Truck,
  Users,
  type LucideIcon,
} from 'lucide-react';
import { ApiError } from '@/core/api/client';
import { sessionStore } from '@/core/auth/session';
import partsImage from '@/assets/images/auto-parts.webp';
import { authApi } from '../data/auth.api';
import { AuthLayout, Divider, authStyles } from './AuthLayout';

const FEATURES: { key: string; Icon: LucideIcon }[] = [
  { key: 'users', Icon: Users },
  { key: 'listings', Icon: Box },
  { key: 'orders', Icon: Truck },
  { key: 'reports', Icon: ChartNoAxesColumnIncreasing },
];

const SECURITY: { key: string; Icon: LucideIcon }[] = [
  { key: 'secureAccess', Icon: ShieldCheck },
  { key: 'roleControl', Icon: LockKeyhole },
  { key: 'activityLogs', Icon: Layers3 },
];

/** Email and password. Admin accounts are made with the API's scripts/create-admin.mjs. */
export function SignInPage() {
  const { t, i18n } = useTranslation();
  const navigate = useNavigate();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [remember, setRemember] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function submit(e: FormEvent) {
    e.preventDefault();
    setBusy(true);
    setError(null);
    try {
      const { accessToken, expiresIn, admin } = await authApi.login(email.trim(), password);
      sessionStore.set(
        {
          userId: admin.id,
          name: admin.name,
          email: admin.email,
          role: admin.role,
          accessToken,
          expiresAt: Date.now() + expiresIn * 1000,
        },
        { remember },
      );
      void navigate({ to: '/' });
    } catch (err) {
      const code = err instanceof ApiError ? err.code : 'UNKNOWN';
      setError(i18n.exists(`auth.errors.${code}`) ? t(`auth.errors.${code}`) : t('common.error'));
    } finally {
      setBusy(false);
    }
  }

  return (
    <AuthLayout
      heroTitle={t('auth.heroTitle')}
      heroCopy={t('auth.heroCopy')}
      backdrop={
        <>
          {/* The warehouse shelves of the parts picture, large and dim on the right, fading into the navy. */}
          <div
            aria-hidden="true"
            style={{ backgroundImage: `url(${partsImage})` }}
            className="pointer-events-none absolute inset-y-0 right-0 w-[70%] bg-[length:auto_260%] bg-[position:100%_0%] bg-no-repeat opacity-45 blur-[1.5px] [mask-image:linear-gradient(to_right,transparent,#000_45%),linear-gradient(to_bottom,#000_55%,transparent_85%)] [mask-composite:intersect] [-webkit-mask-composite:source-in]"
          />
        </>
      }
      art={
        <div className="mx-[-12px] mt-2.5 mb-2 flex h-[230px] min-[600px]:h-[320px] items-center justify-center min-[1024px]:mx-[-25px] min-[1024px]:mt-auto min-[1024px]:mb-3.5 min-[1024px]:h-[34vh] min-[1024px]:max-h-[355px] min-[1024px]:min-h-[245px] short:h-[30vh] short:min-h-[150px]">
          <img
            src={partsImage}
            alt={t('auth.partsAlt')}
            className="h-full w-full object-contain mix-blend-screen drop-shadow-[0_18px_18px_rgba(0,0,0,0.28)] [mask-image:linear-gradient(to_right,transparent,#000_10%,#000_90%,transparent),linear-gradient(to_bottom,transparent,#000_14%,#000_88%,transparent)] [mask-composite:intersect] [-webkit-mask-composite:source-in]"
          />
        </div>
      }
      footer={
        <div className="grid grid-cols-4 gap-2 max-[390px]:grid-cols-2 min-[600px]:gap-3 min-[1024px]:mx-0 min-[1024px]:gap-[9px] min-[1101px]:-ml-[35px] min-[1101px]:gap-4 min-[1440px]:-mr-[35px]">
          {FEATURES.map(({ key, Icon }) => (
            <div
              key={key}
              className="flex min-h-[88px] flex-col items-center justify-center gap-[5px] rounded-[13px] border border-[rgba(174,165,255,0.25)] bg-[rgba(20,27,76,0.36)] text-center text-[11px] leading-[1.25] font-semibold whitespace-pre-line text-white max-[390px]:min-h-[82px] max-[390px]:text-xs min-[600px]:min-h-[104px] min-[600px]:text-sm min-[1024px]:min-h-[100px] min-[1024px]:gap-2 min-[1024px]:rounded-[21px] min-[1024px]:text-[clamp(12px,1.05vw,17px)] min-[1101px]:min-h-[112px] short:min-h-[84px]"
            >
              <Icon strokeWidth={1.8} aria-hidden="true" className="size-[25px] text-[#bd83ff] min-[600px]:size-[30px] min-[1024px]:size-[34px] short:size-7" />
              <span>{t(`auth.features.${key}`)}</span>
            </div>
          ))}
        </div>
      }
      title={t('auth.title')}
      subtitle={t('auth.subtitle')}
    >
      <form onSubmit={submit}>
        <label htmlFor="email" className={authStyles.label}>{t('auth.email')}</label>
        <div className={authStyles.inputWrap}>
          <Mail className="shrink-0 text-[#656987]" size={23} aria-hidden="true" />
          <input
            id="email"
            type="email"
            placeholder={t('auth.emailPlaceholder')}
            value={email}
            onChange={(e) => { setEmail(e.target.value); setError(null); }}
            autoComplete="username"
            required
            className={authStyles.input}
          />
        </div>

        <label htmlFor="password" className={`${authStyles.label} mt-[21px] short:mt-4`}>{t('auth.password')}</label>
        <div className={authStyles.inputWrap}>
          <LockKeyhole className="shrink-0 text-[#656987]" size={23} aria-hidden="true" />
          <input
            id="password"
            type={showPassword ? 'text' : 'password'}
            placeholder={t('auth.passwordPlaceholder')}
            value={password}
            onChange={(e) => { setPassword(e.target.value); setError(null); }}
            autoComplete="current-password"
            required
            className={authStyles.input}
          />
          <button
            type="button"
            onClick={() => setShowPassword(!showPassword)}
            aria-label={showPassword ? t('auth.hidePassword') : t('auth.showPassword')}
            className="grid place-items-center border-0 bg-transparent p-1 text-[#656987]"
          >
            {showPassword ? <EyeOff size={21} /> : <Eye size={21} />}
          </button>
        </div>

        <div className="mt-[19px] mb-[34px] flex flex-wrap items-center justify-between gap-3 text-sm short:mt-3.5 short:mb-5">
          <label className="inline-flex cursor-pointer items-center gap-2.5 font-medium text-[#171a43]">
            <input
              type="checkbox"
              checked={remember}
              onChange={(e) => setRemember(e.target.checked)}
              className="peer absolute size-px opacity-0"
            />
            <span className="relative inline-block size-5 rounded-[5px] border-[1.6px] border-[#8589a0] bg-white peer-checked:border-[#4a13d2] peer-checked:bg-[#4a13d2] peer-checked:after:absolute peer-checked:after:top-0.5 peer-checked:after:left-1.5 peer-checked:after:h-2.5 peer-checked:after:w-[5px] peer-checked:after:rotate-45 peer-checked:after:border-r-2 peer-checked:after:border-b-2 peer-checked:after:border-white peer-checked:after:content-[''] peer-focus-visible:outline-[3px] peer-focus-visible:outline-[rgba(107,50,232,0.25)]" />
            {t('auth.remember')}
          </label>
          <Link to="/forgot-password" className={authStyles.textLink}>
            {t('auth.forgot')}
          </Link>
        </div>

        <button
          type="submit"
          disabled={busy}
          className={authStyles.submit}
        >
          <ArrowRightToLine size={25} strokeWidth={2.6} aria-hidden="true" />
          {busy ? t('common.working') : t('auth.submit')}
        </button>
        {error && (
          <p role="alert" className={authStyles.error}>
            {error}
          </p>
        )}
      </form>

      <Divider>
        <ShieldCheck size={20} className="text-[#4811d2]" aria-hidden="true" /> {t('auth.secured')}
      </Divider>

      <div className="grid grid-cols-3">
        {SECURITY.map(({ key, Icon }, index) => (
          <div
            key={key}
            className={`flex flex-col items-center gap-2 text-center text-sm leading-[1.3] font-medium whitespace-pre-line text-[#15183e] ${index > 0 ? 'border-l border-[#e1e2ea]' : ''}`}
          >
            <Icon strokeWidth={2.2} aria-hidden="true" className="size-[29px] text-[#4d12d5]" />
            <span>{t(`auth.security.${key}`)}</span>
          </div>
        ))}
      </div>
    </AuthLayout>
  );
}
