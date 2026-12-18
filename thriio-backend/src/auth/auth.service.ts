import { HttpStatus, Injectable } from '@nestjs/common';
import { apiError } from '../common/api-error.js';
import type { CodePurpose, MailLocale } from '../mail/mail.types.js';
import { UsersService } from '../users/users.service.js';
import type { RegisterPersonalDto } from './dto/register-personal.dto.js';
import type { RegisterWorkshopDto } from './dto/register-workshop.dto.js';
import { GoogleService } from './google.service.js';
import { OtpService } from './otp.service.js';
import { PasswordService } from './password.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import {
  TokenService,
  resetExpired,
  type Session,
} from './token.service.js';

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
    private readonly passwords: PasswordService,
    private readonly prisma: PrismaService,
  ) {}

  /**
   * Login "Continue": an account with a password asks for it; one without
   * gets an email code straight away.
   */
  async startLogin(
    email: string,
    locale: MailLocale,
  ): Promise<{ method: 'password' | 'code' }> {
    const user = await this.users.findByEmail(email);
    if (!user) throw this.accountNotFound();

    if (user.passwordHash) return { method: 'password' };

    await this.otp.request(email, 'login', locale);
    return { method: 'code' };
  }

  async loginWithPassword(email: string, password: string): Promise<Session> {
    await this.passwords.assertNotLocked(email);

    const user = await this.users.findByEmail(email);
    const ok =
      !!user?.passwordHash &&
      (await this.passwords.matches(password, user.passwordHash));

    if (!user || !ok) {
      await this.passwords.recordFailure(email);
      throw apiError(
        HttpStatus.UNAUTHORIZED,
        'INVALID_CREDENTIALS',
        'Wrong email or password',
      );
    }

    await this.passwords.clearFailures(email);
    return this.tokens.issueSession(user);
  }

  /** "Forgot password?": emails a reset code to a registered email. */
  async forgotPassword(email: string, locale: MailLocale) {
    if (!(await this.users.findByEmail(email))) throw this.accountNotFound();
    await this.otp.request(email, 'reset', locale);
  }

  /**
   * Reset step 2: the code proves the email. Returns a reset token for the
   * new-password screen; the password itself isn't touched yet.
   */
  async verifyResetCode(
    email: string,
    code: string,
  ): Promise<{ resetToken: string }> {
    await this.otp.verify(email, 'reset', code);

    const user = await this.users.findByEmail(email);
    if (!user) throw this.accountNotFound();

    return { resetToken: await this.tokens.resetToken(user) };
  }

  /**
   * Reset step 3: the new password replaces any old one, every device is
   * logged out, and this one is logged in. A token works once.
   */
  async resetPassword(
    resetToken: string,
    newPassword: string,
  ): Promise<Session> {
    const claims = await this.tokens.readResetToken(resetToken);

    const user = await this.prisma.user.findUnique({
      where: { id: claims.userId },
    });
    if (
      !user ||
      this.tokens.passwordVersion(user.passwordHash) !== claims.passwordVersion
    ) {
      throw resetExpired();
    }

    // Only if the password is still the one the token was issued for, so
    // two requests with the same token can't both succeed.
    const { count } = await this.prisma.user.updateMany({
      where: { id: user.id, passwordHash: user.passwordHash },
      data: { passwordHash: await this.passwords.hash(newPassword) },
    });
    if (count === 0) throw resetExpired();

    await this.passwords.clearFailures(user.email);
    await this.tokens.revokeAll(user.id);

    const updated = await this.prisma.user.findUniqueOrThrow({
      where: { id: user.id },
    });
    return this.tokens.issueSession(updated);
  }

  /**
   * Manage profile: creates the first password, or changes it. Changing
   * needs the current password; forgetting it goes through the reset code.
   */
  async setPassword(
    userId: string,
    newPassword: string,
    currentPassword?: string,
  ) {
    const user = await this.users.findById(userId);
    if (!user) throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');

    if (user.passwordHash) {
      await this.passwords.assertNotLocked(user.email);

      const ok =
        !!currentPassword &&
        (await this.passwords.matches(currentPassword, user.passwordHash));
      if (!ok) {
        await this.passwords.recordFailure(user.email);
        throw apiError(
          HttpStatus.BAD_REQUEST,
          'WRONG_PASSWORD',
          'The current password is wrong',
        );
      }
    }

    await this.prisma.user.update({
      where: { id: userId },
      data: { passwordHash: await this.passwords.hash(newPassword) },
    });
    await this.passwords.clearFailures(user.email);
  }

  /**
   * Sends a code. A login code is only sent to a registered email and a
   * registration code only to a new one, so the app can say "not
   * registered" / "already registered" before showing the code step.
   * Checkout accepts both: its code is checked like a registration code.
   */
  async requestCode(
    email: string,
    purpose: CodePurpose | 'checkout',
    locale: MailLocale,
  ) {
    if (purpose === 'checkout') {
      return this.otp.request(email, 'registration', locale);
    }

    const exists = (await this.users.findByEmail(email)) !== null;
    if (purpose === 'login' && !exists) throw this.accountNotFound();
    if (purpose === 'registration' && exists) {
      throw apiError(
        HttpStatus.CONFLICT,
        'EMAIL_ALREADY_USED',
        'This email is already registered',
      );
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

  /** Creates a personal account and signs it in. */
  async registerPersonal(dto: RegisterPersonalDto): Promise<Session> {
    const claims = await this.verifiedClaims(dto);

    const user = await this.users.createPersonal(
      claims.email,
      dto,
      claims.identity,
    );

    return this.tokens.issueSession(user);
  }

  private async verifiedClaims(dto: {
    email: string;
    verificationToken: string;
  }) {
    const claims = await this.tokens.readOnboardingToken(dto.verificationToken);

    if (claims.email !== dto.email) {
      throw apiError(
        HttpStatus.UNAUTHORIZED,
        'INVALID_TOKEN',
        'The email does not match the verified email',
      );
    }

    return claims;
  }

  /** Creates the workshop account and signs it in. */
  async registerWorkshop(dto: RegisterWorkshopDto): Promise<Session> {
    const claims = await this.verifiedClaims(dto);
    const authorizedId = await this.tokens.readAuthorizedIdToken(
      dto.authorizedIdToken,
      claims.email,
    );

    const user = await this.users.createWorkshop(
      claims.email,
      dto,
      authorizedId,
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
