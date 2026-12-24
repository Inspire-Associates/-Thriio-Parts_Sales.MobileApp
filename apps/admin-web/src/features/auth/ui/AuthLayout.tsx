import type { ReactNode } from 'react';
import { useTranslation } from 'react-i18next';
import { ShieldCheck } from 'lucide-react';
import { ThriioLogo } from '@/shared/components/ThriioLogo';

/** The mobile app's logo: white name on the navy panel, navy on the card. */
function Brand({ dark = false }: { dark?: boolean }) {
  return dark ? (
    <ThriioLogo className="h-[56px] max-[390px]:h-9" />
  ) : (
    <ThriioLogo darkBackground className="h-[54px] max-[1023px]:h-11 min-[1101px]:h-[64px]" />
  );
}

/** Shared by the sign-in, forgot-password and reset-password pages. */
export const authStyles = {
  label: 'mb-[9px] block text-base font-bold text-[#11143b]',
  inputWrap:
    'flex h-[53px] items-center rounded-xl short:h-12 border-[1.5px] border-[#d1d3df] bg-white px-4 shadow-[inset_0_1px_2px_rgba(17,20,59,0.02)] transition-[border-color,box-shadow] duration-200 focus-within:border-[#6b32e8] focus-within:shadow-[0_0_0_3px_rgba(107,50,232,0.1)]',
  input:
    'w-full min-w-0 border-0 bg-transparent px-[15px] text-base text-[#171a43] outline-none placeholder:text-[#686b85] focus-visible:outline-none',
  textLink: 'border-0 bg-transparent p-0 font-bold text-[#4811d2] hover:underline',
  submit:
    'flex min-h-[57px] short:min-h-[52px] w-full items-center justify-center gap-3.5 rounded-[14px] border-0 bg-[linear-gradient(105deg,#5c10e9_0%,#3f05c9_100%)] px-4 text-[21px] font-bold text-white shadow-[0_8px_18px_rgba(70,16,202,0.2)] transition-[transform,box-shadow] duration-200 hover:-translate-y-px hover:shadow-[0_12px_22px_rgba(70,16,202,0.28)] active:translate-y-0 disabled:cursor-wait disabled:opacity-80 max-[390px]:text-lg',
  error:
    'mt-3.5 mb-0 rounded-[9px] border border-[#f5c2c7] bg-[#fdf0f1] px-[13px] py-[11px] text-[13px] leading-[1.45] text-[#8a1c2b]',
  info:
    'm-0 rounded-[9px] border border-[#e3d9ff] bg-[#f4f0ff] px-[13px] py-[11px] text-[13px] leading-[1.45] text-[#3c287d]',
};

/** A line with a label in the middle: "Secured by ...", "Remember your password?". */
export function Divider({ children, wrap = false }: { children: ReactNode; wrap?: boolean }) {
  return (
    <div className="mt-[31px] mb-[25px] flex items-center gap-3.5 short:mt-5 short:mb-4 text-[13px] text-[#181a43] max-[390px]:gap-2 max-[390px]:text-[10px]">
      <span className="h-px min-w-6 flex-1 bg-[#c7c9d7]" />
      <div className={`inline-flex items-center gap-[9px] max-[390px]:gap-[5px] ${wrap ? 'text-center max-[390px]:text-xs' : 'whitespace-nowrap'}`}>
        {children}
      </div>
      <span className="h-px min-w-6 flex-1 bg-[#c7c9d7]" />
    </div>
  );
}

type Props = {
  heroTitle: string;
  heroCopy: string;
  /** The picture between the copy and the bottom of the navy panel. */
  art: ReactNode;
  /** A dim backdrop behind the navy panel's content (sign-in only). */
  backdrop?: ReactNode;
  /** Under the art (sign-in: the feature cards). */
  footer?: ReactNode;
  title: string;
  subtitle: string;
  children: ReactNode;
};

/** Navy brand panel on the left (on top on phones), the white card on the right. */
export function AuthLayout({ heroTitle, heroCopy, art, backdrop, footer, title, subtitle, children }: Props) {
  const { t } = useTranslation();

  return (
    <main className="min-h-dvh overflow-visible bg-[#eef0ff] font-sans text-[#11143b] antialiased min-[1024px]:grid min-[1024px]:grid-cols-2 min-[1024px]:overflow-hidden min-[1101px]:grid-cols-[56.5%_43.5%]">
      {/* ---- Navy panel */}
      <section className="relative flex items-stretch overflow-hidden bg-[linear-gradient(112deg,rgba(4,12,48,0.98)_0%,rgba(8,17,54,0.96)_48%,rgba(9,19,58,0.9)_100%),radial-gradient(circle_at_70%_48%,#203a70,#0a1238_70%)] px-[25px] pt-[30px] pb-7 text-white min-[1024px]:min-h-dvh min-[600px]:px-10 min-[600px]:pt-10 min-[1024px]:pr-[84px] min-[1024px]:pl-[34px] min-[1024px]:pt-[clamp(34px,4.1vw,70px)] min-[1024px]:pb-9 short:pt-7 short:pb-6 min-[1101px]:pl-[clamp(34px,6.4vw,108px)] min-[1101px]:pr-[max(84px,6.4vw)]">
        <div className="pointer-events-none absolute inset-0 bg-[linear-gradient(90deg,transparent_0_70%,rgba(4,10,37,0.2)),repeating-linear-gradient(125deg,transparent_0_100px,rgba(255,255,255,0.018)_101px_103px)]" />
        <div className="pointer-events-none absolute bottom-[12%] -left-[170px] h-[200px] w-[320px] rounded-full bg-[rgba(104,35,235,0.24)] blur-[60px]" />
        <div className="pointer-events-none absolute top-[20%] -right-[100px] h-[220px] w-[250px] rounded-full bg-[rgba(0,159,255,0.12)] blur-[60px]" />
        {backdrop}
        {/* Purple swoosh on the left, behind the art. */}
        <div className="pointer-events-none absolute top-[62%] -left-[22%] h-[260px] w-[55%] -rotate-[14deg] rounded-[50%] border-t-[26px] border-[rgba(122,42,255,0.75)] max-[1023px]:top-[48%]" />

        <div className="relative z-[2] flex w-full max-w-[790px] flex-col">
          <Brand />
          <div className="mt-[25px] w-fit rounded-[30px] bg-[linear-gradient(100deg,#a34be9,#5434d9)] px-[17px] py-2 text-[15px] font-bold shadow-[0_8px_25px_rgba(93,47,226,0.25)] min-[1024px]:mt-9 short:mt-5 min-[1024px]:px-[21px] min-[1024px]:py-[9px] min-[1024px]:text-lg">
            {t('auth.portal')}
          </div>
          <h1 className="mt-[18px] mb-3 font-sans text-[clamp(30px,8vw,42px)] leading-[1.08] font-extrabold tracking-[-1.9px] whitespace-pre-line text-white min-[600px]:text-[46px] min-[1024px]:mt-[22px] min-[1024px]:text-[clamp(32px,3.45vw,58px)] short:mt-3 short:text-[clamp(28px,2.9vw,46px)]">
            {heroTitle}
          </h1>
          <p className="m-0 max-w-[640px] text-[15px] min-[600px]:text-lg leading-[1.45] tracking-[-0.3px] text-[#f0f2ff] min-[1024px]:text-[clamp(15px,1.45vw,23px)]">
            {heroCopy}
          </p>
          {art}
          {footer}
        </div>
        <div className="pointer-events-none absolute -right-[3%] -bottom-[150px] -left-[12%] h-[180px] -rotate-[8deg] rounded-[50%] border-t-[24px] border-[rgba(122,42,255,0.72)]" />
      </section>

      {/* ---- Card */}
      <section className="relative flex items-center justify-center bg-[radial-gradient(ellipse_at_75%_20%,#fff_0%,#f4f5ff_48%,#e9ecff_100%)] px-[18px] pt-7 pb-[42px] min-[1024px]:min-h-dvh min-[1024px]:p-7 min-[1101px]:px-[clamp(28px,4vw,72px)] min-[1101px]:py-[38px] short:py-4">
        <div className="pointer-events-none absolute top-[-10%] left-[-65px] hidden h-[120%] w-[120px] rounded-[50%] bg-[#f4f5ff] min-[1024px]:block" />

        <div className="relative z-[1] w-[min(100%,560px)] rounded-[23px] bg-white/95 px-[22px] py-[27px] shadow-[0_22px_55px_rgba(36,43,101,0.12),0_3px_12px_rgba(36,43,101,0.04)] min-[1024px]:w-[min(100%,650px)] min-[1024px]:rounded-[32px] min-[1024px]:px-[27px] min-[1024px]:py-8 min-[1101px]:p-[clamp(30px,3.3vw,52px)] short:py-6">
          <header className="flex flex-wrap items-center justify-between gap-3">
            <Brand dark />
            <div className="inline-flex items-center gap-[9px] rounded-[28px] border border-[#e3dcfa] bg-[#f8f6ff] px-[15px] py-[9px] text-sm font-bold whitespace-nowrap text-[#4013c8] max-[1100px]:px-2.5 max-[1100px]:py-2 max-[1100px]:text-xs max-[390px]:gap-[5px] max-[390px]:text-[11px]">
              <ShieldCheck size={20} strokeWidth={2.4} className="max-[390px]:w-[17px]" /> {t('auth.portal')}
            </div>
          </header>

          <div className="mt-[29px] mb-[25px] text-center min-[1024px]:mt-9 min-[1024px]:mb-[29px] short:mt-5 short:mb-5">
            <h2 className="mb-2 font-sans text-[clamp(30px,3vw,43px)] leading-[1.12] font-extrabold tracking-[-1.7px] text-[#11143b]">
              {title}
            </h2>
            <p className="m-0 text-[clamp(14px,1.2vw,18px)] leading-normal text-[#4b4d6c]">{subtitle}</p>
          </div>

          {children}
        </div>
      </section>
    </main>
  );
}
