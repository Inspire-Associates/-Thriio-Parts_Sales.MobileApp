import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createHmac, randomInt, timingSafeEqual } from 'node:crypto';
import type { Redis } from 'ioredis';
import { apiError } from '../common/api-error.js';
import { MailService } from '../mail/mail.service.js';
import type { CodePurpose, MailLocale } from '../mail/mail.types.js';
import { REDIS } from '../redis/redis.module.js';

/** Code valid 5 minutes. */
export const CODE_TTL_SECONDS = 5 * 60;

/** Matches the app's 02:00 "Resend Code" countdown. */
export const RESEND_LOCK_SECONDS = 2 * 60;

export const MAX_ATTEMPTS = 5;

/**
 * 6-digit email codes, kept in Redis:
 * - `otp:{purpose}:{email}` hash { hash, attempts }, expires after 5 min
 * - `otp:lock:{purpose}:{email}` blocks a new code for 2 min
 *
 * Only an HMAC of the code is stored; a code works once.
 */
@Injectable()
export class OtpService {
  private readonly logger = new Logger(OtpService.name);
  private readonly secret: string;
  private readonly devCode?: string;

  constructor(
    config: ConfigService,
    @Inject(REDIS) private readonly redis: Redis,
    private readonly mail: MailService,
  ) {
    this.secret = config.getOrThrow<string>('OTP_HMAC_SECRET');

    const devCode = config.get<string>('OTP_DEV_CODE')?.trim();
    const production = config.get<string>('NODE_ENV') === 'production';

    if (devCode && !production) {
      this.devCode = devCode;
      this.logger.warn('OTP_DEV_CODE is set: every code is the dev code.');
    }
  }

  async request(email: string, purpose: CodePurpose, locale: MailLocale) {
    const lock = await this.redis.set(
      this.lockKey(purpose, email),
      '1',
      'EX',
      RESEND_LOCK_SECONDS,
      'NX',
    );

    if (lock === null) {
      const retryAfter = await this.redis.ttl(this.lockKey(purpose, email));
      throw apiError(
        HttpStatus.TOO_MANY_REQUESTS,
        'TOO_MANY_REQUESTS',
        'Wait before asking for a new code',
        { retryAfter },
      );
    }

    const code =
      this.devCode ?? randomInt(0, 1_000_000).toString().padStart(6, '0');
    const key = this.codeKey(purpose, email);

    await this.redis
      .multi()
      .del(key)
      .hset(key, { hash: this.hash(purpose, email, code), attempts: '0' })
      .expire(key, CODE_TTL_SECONDS)
      .exec();

    await this.mail.sendVerificationCode({
      to: email,
      code,
      purpose,
      locale,
      validMinutes: CODE_TTL_SECONDS / 60,
    });
  }

  /** Throws EXPIRED_CODE, TOO_MANY_ATTEMPTS or INVALID_CODE. */
  async verify(email: string, purpose: CodePurpose, code: string) {
    const key = this.codeKey(purpose, email);
    const stored = await this.redis.hgetall(key);

    if (!stored.hash) {
      throw apiError(HttpStatus.GONE, 'EXPIRED_CODE', 'The code has expired');
    }

    if (Number(stored.attempts) >= MAX_ATTEMPTS) {
      await this.redis.del(key);
      throw apiError(
        HttpStatus.TOO_MANY_REQUESTS,
        'TOO_MANY_ATTEMPTS',
        'Too many attempts, ask for a new code',
      );
    }

    const expected = Buffer.from(stored.hash, 'hex');
    const actual = Buffer.from(this.hash(purpose, email, code), 'hex');

    if (
      expected.length !== actual.length ||
      !timingSafeEqual(expected, actual)
    ) {
      const attempts = await this.redis.hincrby(key, 'attempts', 1);

      if (attempts >= MAX_ATTEMPTS) await this.redis.del(key);

      throw apiError(HttpStatus.BAD_REQUEST, 'INVALID_CODE', 'Wrong code');
    }

    // Single use. The resend lock stays so codes can't be farmed.
    await this.redis.del(key);
  }

  private hash(purpose: CodePurpose, email: string, code: string) {
    return createHmac('sha256', this.secret)
      .update(`${purpose}:${email}:${code}`)
      .digest('hex');
  }

  private codeKey(purpose: CodePurpose, email: string) {
    return `otp:${purpose}:${email}`;
  }

  private lockKey(purpose: CodePurpose, email: string) {
    return `otp:lock:${purpose}:${email}`;
  }
}
