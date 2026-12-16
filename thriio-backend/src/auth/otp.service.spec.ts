import { HttpException } from '@nestjs/common';
import type { ConfigService } from '@nestjs/config';
import type { Redis } from 'ioredis';
import type { MailService } from '../mail/mail.service.js';
import type { VerificationCodeJob } from '../mail/mail.types.js';
import {
  MAX_ATTEMPTS,
  OtpService,
  RESEND_LOCK_SECONDS,
} from './otp.service.js';

/** Just the Redis commands OtpService uses, in memory. */
class FakeRedis {
  strings = new Map<string, string>();
  hashes = new Map<string, Record<string, string>>();
  ttls = new Map<string, number>();

  async set(key: string, value: string, _ex: 'EX', seconds: number, _nx: 'NX') {
    if (this.strings.has(key)) return null;
    this.strings.set(key, value);
    this.ttls.set(key, seconds);
    return 'OK';
  }

  async ttl(key: string) {
    return this.ttls.get(key) ?? -2;
  }

  async hgetall(key: string) {
    return { ...this.hashes.get(key) };
  }

  async hincrby(key: string, field: string, by: number) {
    const hash = this.hashes.get(key) ?? {};
    hash[field] = String(Number(hash[field] ?? 0) + by);
    this.hashes.set(key, hash);
    return Number(hash[field]);
  }

  async del(key: string) {
    this.hashes.delete(key);
    this.strings.delete(key);
    return 1;
  }

  multi() {
    const ops: Array<() => void> = [];
    const chain = {
      del: (key: string) => (ops.push(() => this.hashes.delete(key)), chain),
      hset: (key: string, values: Record<string, string>) => (
        ops.push(() => this.hashes.set(key, { ...values })),
        chain
      ),
      expire: (key: string, seconds: number) => (
        ops.push(() => this.ttls.set(key, seconds)),
        chain
      ),
      exec: async () => ops.forEach((op) => op()),
    };
    return chain;
  }

  /** Simulates the 2-minute lock running out. */
  expireLocks() {
    for (const key of this.strings.keys()) {
      if (key.startsWith('otp:lock:')) this.strings.delete(key);
    }
  }
}

function setup(env: Record<string, string> = {}) {
  const values: Record<string, string> = {
    OTP_HMAC_SECRET: 'test-secret',
    NODE_ENV: 'test',
    ...env,
  };
  const config = {
    get: (key: string) => values[key],
    getOrThrow: (key: string) => values[key],
  } as unknown as ConfigService;

  const redis = new FakeRedis();
  const sent: VerificationCodeJob[] = [];
  const mail = {
    sendVerificationCode: async (job: VerificationCodeJob) => {
      sent.push(job);
    },
  } as unknown as MailService;

  const otp = new OtpService(config, redis as unknown as Redis, mail);
  return { otp, redis, sent };
}

function codeOf(error: unknown) {
  return ((error as HttpException).getResponse() as { code: string }).code;
}

const email = 'garage@example.fr';

describe('OtpService', () => {
  it('emails a 6-digit code and stores only its hash', async () => {
    const { otp, redis, sent } = setup();

    await otp.request(email, 'login', 'fr');

    expect(sent).toHaveLength(1);
    expect(sent[0]).toMatchObject({
      to: email,
      purpose: 'login',
      locale: 'fr',
      validMinutes: 5,
    });
    expect(sent[0].code).toMatch(/^\d{6}$/);

    const stored = redis.hashes.get(`otp:login:${email}`)!;
    expect(stored.hash).not.toContain(sent[0].code);
    expect(redis.ttls.get(`otp:login:${email}`)).toBe(300);
  });

  it('blocks a new code for 2 minutes', async () => {
    const { otp, redis } = setup();

    await otp.request(email, 'login', 'en');
    expect(redis.ttls.get(`otp:lock:login:${email}`)).toBe(RESEND_LOCK_SECONDS);

    const error = await otp.request(email, 'login', 'en').catch((e) => e);
    expect(codeOf(error)).toBe('TOO_MANY_REQUESTS');

    // Login and registration codes are separate.
    await expect(
      otp.request(email, 'registration', 'en'),
    ).resolves.toBeUndefined();
  });

  it('accepts the right code once', async () => {
    const { otp, sent } = setup();
    await otp.request(email, 'login', 'fr');

    await expect(
      otp.verify(email, 'login', sent[0].code),
    ).resolves.toBeUndefined();

    const reused = await otp
      .verify(email, 'login', sent[0].code)
      .catch((e) => e);
    expect(codeOf(reused)).toBe('EXPIRED_CODE');
  });

  it('rejects a code for the other purpose', async () => {
    const { otp, sent } = setup();
    await otp.request(email, 'login', 'fr');

    const error = await otp
      .verify(email, 'registration', sent[0].code)
      .catch((e) => e);
    expect(codeOf(error)).toBe('EXPIRED_CODE');
  });

  it(`stops after ${MAX_ATTEMPTS} wrong codes`, async () => {
    const { otp, sent } = setup();
    await otp.request(email, 'login', 'fr');
    const wrong = sent[0].code === '000000' ? '111111' : '000000';

    for (let i = 0; i < MAX_ATTEMPTS; i++) {
      const error = await otp.verify(email, 'login', wrong).catch((e) => e);
      expect(codeOf(error)).toBe('INVALID_CODE');
    }

    // Even the right code is refused now: a new code is needed.
    const error = await otp
      .verify(email, 'login', sent[0].code)
      .catch((e) => e);
    expect(codeOf(error)).toBe('EXPIRED_CODE');
  });

  it('a new code replaces the old one', async () => {
    const { otp, redis, sent } = setup({ OTP_DEV_CODE: '' });
    await otp.request(email, 'login', 'fr');
    redis.expireLocks();
    await otp.request(email, 'login', 'fr');

    await expect(
      otp.verify(email, 'login', sent[1].code),
    ).resolves.toBeUndefined();
  });

  it('uses OTP_DEV_CODE outside production only', async () => {
    const dev = setup({ OTP_DEV_CODE: '123456' });
    await dev.otp.request(email, 'login', 'fr');
    expect(dev.sent[0].code).toBe('123456');

    const prod = setup({ OTP_DEV_CODE: '123456', NODE_ENV: 'production' });
    await prod.otp.request(email, 'login', 'fr');
    // A random code could equal 123456 once in a million; fine for a test.
    expect(prod.sent[0].code).not.toBe('123456');
  });
});
