export const MAIL_QUEUE = 'mail';

export type CodePurpose = 'login' | 'registration' | 'reset';
export type MailLocale = 'fr' | 'en';

export interface VerificationCodeJob {
  to: string;
  code: string;
  purpose: CodePurpose;
  locale: MailLocale;
  validMinutes: number;
}
