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

  private hash(token: string) {
    return createHash('sha256').update(token).digest('hex');
  }
}
