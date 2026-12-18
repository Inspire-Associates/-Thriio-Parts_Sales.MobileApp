import { HttpStatus, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { createHash, randomBytes } from 'node:crypto';
import { apiError } from '../common/api-error.js';
import type { User } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { toPublicUser, type PublicUser } from '../users/users.service.js';

const ACCESS_TTL_SECONDS = 15 * 60;
const REFRESH_TTL_DAYS = 30;
const ONBOARDING_TTL_SECONDS = 30 * 60;
const RESET_TTL_SECONDS = 10 * 60;

/** An uploaded ID must be used within an hour (the file is kept for 2). */
export const AUTHORIZED_ID_TTL_SECONDS = 60 * 60;

/** A workshop's authorized-person ID, uploaded before the account exists. */
export interface UploadedAuthorizedId {
  key: string;
  fileName: string;
  contentType: string;
  size: number;
}

export interface ResetClaims {
  userId: string;
  passwordVersion: string;
}

/** The reset step took too long or was already used. */
export function resetExpired() {
  return apiError(
    HttpStatus.GONE,
    'EXPIRED_CODE',
    'Ask for a new reset code',
  );
}

export interface Session {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
  user: PublicUser;
}

export interface OnboardingIdentity {
  provider: 'GOOGLE';
  subject: string;
}

export interface OnboardingClaims {
  email: string;
  identity?: OnboardingIdentity;
}

export interface AccessPayload {
  sub: string;
  role: string;
}

/**
 * Access token: JWT, 15 minutes.
 * Refresh token: random, 30 days, stored hashed, rotated on every use.
 * Onboarding token: JWT, 30 minutes, proves an email was verified during
 * registration.
 * Reset token: JWT, 10 minutes, proves a password reset code was right.
 */
@Injectable()
export class TokenService {
  private readonly accessSecret: string;
  private readonly onboardingSecret: string;

  constructor(
    private readonly jwt: JwtService,
    private readonly prisma: PrismaService,
    config: ConfigService,
  ) {
    this.accessSecret = config.getOrThrow<string>('JWT_ACCESS_SECRET');
    this.onboardingSecret = config.getOrThrow<string>('JWT_ONBOARDING_SECRET');
  }

  async issueSession(user: User): Promise<Session> {
    const accessToken = await this.jwt.signAsync(
      { sub: user.id, role: user.role } satisfies AccessPayload,
      { secret: this.accessSecret, expiresIn: ACCESS_TTL_SECONDS },
    );

    const refreshToken = randomBytes(48).toString('base64url');

    await this.prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash: this.hash(refreshToken),
        expiresAt: new Date(Date.now() + REFRESH_TTL_DAYS * 24 * 3600 * 1000),
      },
    });

    return {
      accessToken,
      refreshToken,
      expiresIn: ACCESS_TTL_SECONDS,
      user: toPublicUser(user),
    };
  }

  async verifyAccess(token: string): Promise<AccessPayload> {
    try {
      return await this.jwt.verifyAsync<AccessPayload>(token, {
        secret: this.accessSecret,
      });
    } catch {
      throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    }
  }

  /** Swaps a refresh token for a new session; the old one stops working. */
  async refresh(refreshToken: string): Promise<Session> {
    const stored = await this.prisma.refreshToken.findUnique({
      where: { tokenHash: this.hash(refreshToken) },
      include: { user: true },
    });

    if (!stored || stored.revokedAt || stored.expiresAt < new Date()) {
      throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    }

    await this.prisma.refreshToken.update({
      where: { id: stored.id },
      data: { revokedAt: new Date() },
    });

    return this.issueSession(stored.user);
  }

  /** Logs every device out, e.g. after a password reset. */
  async revokeAll(userId: string) {
    await this.prisma.refreshToken.updateMany({
      where: { userId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }

  async revoke(refreshToken: string) {
    await this.prisma.refreshToken.updateMany({
      where: { tokenHash: this.hash(refreshToken), revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }

  /**
   * Proof that [email] was verified (email code or Google). A Google
   * identity rides along so the account is linked when it is created.
   */
  onboardingToken(email: string, identity?: OnboardingIdentity) {
    return this.jwt.signAsync(
      { sub: email, typ: 'onboarding', ...(identity ? { idp: identity } : {}) },
      { secret: this.onboardingSecret, expiresIn: ONBOARDING_TTL_SECONDS },
    );
  }

  async readOnboardingToken(token: string): Promise<OnboardingClaims> {
    try {
      const payload = await this.jwt.verifyAsync<{
        sub: string;
        typ: string;
        idp?: OnboardingIdentity;
      }>(token, { secret: this.onboardingSecret });
      if (payload.typ !== 'onboarding') throw new Error('wrong type');
      return { email: payload.sub, identity: payload.idp };
    } catch {
      throw apiError(
        HttpStatus.UNAUTHORIZED,
        'INVALID_TOKEN',
        'Verify your email again',
      );
    }
  }

  /**
   * "Forgot password?": proof the reset code was right, for the next
   * screen where the new password is typed. It names the password it
   * replaces ([passwordVersion]), so it works once: after the reset the
   * password differs and the token no longer matches.
   */
  resetToken(user: Pick<User, 'id' | 'passwordHash'>) {
    return this.jwt.signAsync(
      {
        sub: user.id,
        typ: 'reset',
        pwv: this.passwordVersion(user.passwordHash),
      },
      { secret: this.onboardingSecret, expiresIn: RESET_TTL_SECONDS },
    );
  }

  /** Throws EXPIRED_CODE: the user asks for a new code. */
  async readResetToken(token: string): Promise<ResetClaims> {
    try {
      const payload = await this.jwt.verifyAsync<{
        sub: string;
        typ: string;
        pwv: string;
      }>(token, { secret: this.onboardingSecret });
      if (payload.typ !== 'reset') throw new Error('wrong type');
      return { userId: payload.sub, passwordVersion: payload.pwv };
    } catch {
      throw resetExpired();
    }
  }

  /**
   * Workshop registration: proof that [email]'s authorized ID was uploaded
   * to [file].key. Sent back with "Create Account".
   */
  authorizedIdToken(email: string, file: UploadedAuthorizedId) {
    return this.jwt.signAsync(
      { sub: email, typ: 'authorized-id', file },
      { secret: this.onboardingSecret, expiresIn: AUTHORIZED_ID_TTL_SECONDS },
    );
  }

  /** Throws AUTHORIZED_ID_REQUIRED: the ID must be uploaded again. */
  async readAuthorizedIdToken(
    token: string,
    email: string,
  ): Promise<UploadedAuthorizedId> {
    try {
      const payload = await this.jwt.verifyAsync<{
        sub: string;
        typ: string;
        file: UploadedAuthorizedId;
      }>(token, { secret: this.onboardingSecret });
      if (payload.typ !== 'authorized-id' || payload.sub !== email) {
        throw new Error('wrong token');
      }
      return payload.file;
    } catch {
      throw apiError(
        HttpStatus.BAD_REQUEST,
        'AUTHORIZED_ID_REQUIRED',
        "Upload the authorized person's ID again",
      );
    }
  }

  /** A short fingerprint of the stored hash; '' when there is none. */
  passwordVersion(passwordHash: string | null) {
    return this.hash(passwordHash ?? '').slice(0, 24);
  }

  private hash(token: string) {
    return createHash('sha256').update(token).digest('hex');
  }
}
