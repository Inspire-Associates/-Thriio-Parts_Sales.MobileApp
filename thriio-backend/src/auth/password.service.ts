import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import { randomBytes, scrypt, timingSafeEqual } from 'node:crypto';
import type { Redis } from 'ioredis';
import { apiError } from '../common/api-error.js';
import { REDIS } from '../redis/redis.module.js';

/** Wrong passwords allowed per email before a pause. */
export const MAX_PASSWORD_FAILURES = 5;

/** The pause after too many wrong passwords. */
export const PASSWORD_LOCK_SECONDS = 15 * 60;

// scrypt cost: 2^15, about 50 ms and 32 MiB per hash.
const N = 32768;
const R = 8;
const P = 1;
const KEY_LENGTH = 32;
const MAX_MEMORY = 64 * 1024 * 1024;

function derive(
  password: string,
  salt: Buffer,
  n: number,
  r: number,
  p: number,
  length: number,
) {
  return new Promise<Buffer>((resolve, reject) => {
    scrypt(
      password.normalize('NFKC'),
      salt,
      length,
      { N: n, r, p, maxmem: MAX_MEMORY },
      (error, key) => (error ? reject(error) : resolve(key)),
    );
  });
}

/**
 * Optional passwords: hashing and the wrong-password counter.
 *
 * A hash reads `scrypt$N$r$p$salt$key` (base64url), so the cost can rise
 * later without breaking older hashes. Failures are counted in Redis under
 * `pwfail:{email}`; the counter resets on a right password or a reset.
 */
@Injectable()
export class PasswordService {
  constructor(@Inject(REDIS) private readonly redis: Redis) {}

  async hash(password: string) {
    const salt = randomBytes(16);
    const key = await derive(password, salt, N, R, P, KEY_LENGTH);
    return [
      'scrypt',
      N,
      R,
      P,
      salt.toString('base64url'),
      key.toString('base64url'),
    ].join('$');
  }

  async matches(password: string, stored: string) {
    const [scheme, n, r, p, salt, key] = stored.split('$');
    if (scheme !== 'scrypt' || !salt || !key) return false;

    const expected = Buffer.from(key, 'base64url');
    const actual = await derive(
      password,
      Buffer.from(salt, 'base64url'),
      Number(n),
      Number(r),
      Number(p),
      expected.length,
    );
    return timingSafeEqual(expected, actual);
  }

  /** Throws TOO_MANY_ATTEMPTS while the email is paused. */
  async assertNotLocked(email: string) {
    const failures = Number(await this.redis.get(this.failKey(email)));
    if (failures < MAX_PASSWORD_FAILURES) return;

    const retryAfter = await this.redis.ttl(this.failKey(email));
    throw apiError(
      HttpStatus.TOO_MANY_REQUESTS,
      'TOO_MANY_ATTEMPTS',
      'Too many wrong passwords, try again later or reset your password',
      { retryAfter },
    );
  }

  async recordFailure(email: string) {
    const key = this.failKey(email);
    const failures = await this.redis.incr(key);
    // The pause starts from the first failure and is not extended.
    if (failures === 1) await this.redis.expire(key, PASSWORD_LOCK_SECONDS);
  }

  async clearFailures(email: string) {
    await this.redis.del(this.failKey(email));
  }

  private failKey(email: string) {
    return `pwfail:${email}`;
  }
}
