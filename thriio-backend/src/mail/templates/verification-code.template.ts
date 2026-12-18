import type { VerificationCodeJob } from '../mail.types.js';

export interface RenderedEmail {
  subject: string;
  text: string;
  html: string;
}

const copy = {
  fr: {
    subject: (code: string) => `${code} est votre code de vérification Thriio`,
    intro: {
      login: 'Utilisez ce code pour vous connecter à Thriio :',
      registration: 'Utilisez ce code pour vérifier votre adresse e-mail :',
      reset: 'Utilisez ce code pour choisir un nouveau mot de passe :',
    },
    valid: (minutes: number) => `Ce code est valable ${minutes} minutes.`,
    ignore:
      "Si vous n'êtes pas à l'origine de cette demande, ignorez cet e-mail. Ne communiquez jamais ce code.",
  },
  en: {
    subject: (code: string) => `${code} is your Thriio verification code`,
    intro: {
      login: 'Use this code to log in to Thriio:',
      registration: 'Use this code to verify your email address:',
      reset: 'Use this code to set a new password:',
    },
    valid: (minutes: number) => `This code is valid for ${minutes} minutes.`,
    ignore:
      "If you didn't ask for this, ignore this email. Never share this code.",
  },
} as const;

/** French / English email with the 4-digit code. */
export function renderVerificationCodeEmail(
  job: VerificationCodeJob,
): RenderedEmail {
  const t = copy[job.locale];
  const intro = t.intro[job.purpose];
  const valid = t.valid(job.validMinutes);

  const text = `${intro}\n\n${job.code}\n\n${valid}\n${t.ignore}\n\nThriio`;

  const html = `<!doctype html>
<html lang="${job.locale}">
  <body style="margin:0;background:#F4F5FA;font-family:Arial,Helvetica,sans-serif">
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0">
      <tr><td align="center" style="padding:32px 16px">
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0"
               style="max-width:480px;background:#FFFFFF;border-radius:16px;padding:32px">
          <tr><td style="font-size:24px;font-weight:800;color:#0B1F4D">Thriio</td></tr>
          <tr><td style="padding-top:20px;font-size:16px;color:#1F2937">${intro}</td></tr>
          <tr><td style="padding:20px 0;font-size:36px;font-weight:800;letter-spacing:10px;color:#0B1F4D">${job.code}</td></tr>
          <tr><td style="font-size:14px;color:#4B5563">${valid}</td></tr>
          <tr><td style="padding-top:16px;font-size:13px;color:#6B7280">${t.ignore}</td></tr>
        </table>
      </td></tr>
    </table>
  </body>
</html>`;

  return { subject: t.subject(job.code), text, html };
}
