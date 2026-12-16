import { renderVerificationCodeEmail } from './verification-code.template.js';

describe('renderVerificationCodeEmail', () => {
  it('writes French and English emails with the code', () => {
    const fr = renderVerificationCodeEmail({
      to: 'a@b.fr',
      code: '482913',
      purpose: 'login',
      locale: 'fr',
      validMinutes: 5,
    });
    expect(fr.subject).toBe('482913 est votre code de vérification Thriio');
    expect(fr.text).toContain('valable 5 minutes');
    expect(fr.html).toContain('482913');

    const en = renderVerificationCodeEmail({
      to: 'a@b.fr',
      code: '482913',
      purpose: 'registration',
      locale: 'en',
      validMinutes: 5,
    });
    expect(en.subject).toBe('482913 is your Thriio verification code');
    expect(en.text).toContain('verify your email address');
  });
});
