import { HttpStatus, Injectable } from '@nestjs/common';
import { apiError } from '../common/api-error.js';
import type { CodePurpose, MailLocale } from '../mail/mail.types.js';
import { UsersService } from '../users/users.service.js';
import type { RegisterWorkshopDto } from './dto/register-workshop.dto.js';
import { GoogleService } from './google.service.js';
import { OtpService } from './otp.service.js';
import { TokenService, type Session } from './token.service.js';

export type RegistrationCheck =
  | { status: 'available'; onboardingToken: string }
  | ({ status: 'accountExists' } & Session);

/** The sign-in and sign-up flows, on top of codes, tokens and users. */
@Injectable()
export class AuthService {
  constructor(
    private readonly otp: OtpService,
    private readonly tokens: TokenService,
    private readonly google: GoogleService,
    private readonly users: UsersService,
  ) {}

  /**
   * Sends a code. A login code is only sent to a registered email, so the
   * app can say "not registered" before showing the code step.
   */
  async requestCode(email: string, purpose: CodePurpose, locale: MailLocale) {
    if (purpose === 'login' && !(await this.users.findByEmail(email))) {
      throw this.accountNotFound();
    }

    await this.otp.request(email, purpose, locale);
  }

  /** Login: the code proves the email, then the account is looked up. */
  async loginWithCode(email: string, code: string): Promise<Session> {
    await this.otp.verify(email, 'login', code);

    const user = await this.users.findByEmail(email);
    if (!user) throw this.accountNotFound();

    return this.tokens.issueSession(user);
  }

  /**
   * Registration, right after step 1. Account roles are only revealed now
   * that the email is proven. An existing account is signed in, so the
   * app's "Log In" button needs no second code.
   */
  async verifyRegistrationCode(
    email: string,
    code: string,
  ): Promise<RegistrationCheck> {
    await this.otp.verify(email, 'registration', code);

    const user = await this.users.findByEmail(email);
    if (user) {
      return {
        status: 'accountExists',
        ...(await this.tokens.issueSession(user)),
      };
    }

    return {
      status: 'available',
      onboardingToken: await this.tokens.onboardingToken(email),
    };
  }

  async loginWithGoogle(idToken: string): Promise<Session> {
    const identity = await this.google.verify(idToken);

    const user = await this.users.findBySocialIdentity(identity);
    if (!user) throw this.accountNotFound();

    return this.tokens.issueSession(user);
  }

  /** Registration with Google: no email code, Google verified the email. */
  async registerWithGoogle(idToken: string) {
    const identity = await this.google.verify(idToken);

    if (await this.users.findByEmail(identity.email)) {
      throw apiError(
        HttpStatus.CONFLICT,
        'EMAIL_ALREADY_USED',
        'This email already has a Thriio account',
      );
    }

    return {
      status: 'available' as const,
      email: identity.email,
      fullName: identity.fullName,
      onboardingToken: await this.tokens.onboardingToken(identity.email, {
        provider: identity.provider,
        subject: identity.subject,
      }),
    };
  }

  /** Creates the workshop account and signs it in. */
  async registerWorkshop(dto: RegisterWorkshopDto): Promise<Session> {
    const claims = await this.tokens.readOnboardingToken(dto.verificationToken);

    if (claims.email !== dto.email) {
      throw apiError(
        HttpStatus.UNAUTHORIZED,
        'INVALID_TOKEN',
        'The email does not match the verified email',
      );
    }

    const user = await this.users.createWorkshop(
      claims.email,
      dto,
      claims.identity,
    );

    return this.tokens.issueSession(user);
  }

  private accountNotFound() {
    return apiError(
      HttpStatus.NOT_FOUND,
      'ACCOUNT_NOT_FOUND',
      'No Thriio account uses this email',
    );
  }
}
