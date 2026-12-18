import type { UsersService } from '../users/users.service.js';
import { AuthService } from './auth.service.js';
import type { GoogleService } from './google.service.js';
import type { OtpService } from './otp.service.js';
import { PasswordService } from './password.service.js';
import type { PrismaService } from '../prisma/prisma.service.js';
import { TokenService } from './token.service.js';
import type { Redis } from 'ioredis';
import type { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';

/** The counter commands PasswordService uses, in memory. */
class FakeRedis {
  values = new Map<string, string>();
  async get(key: string) {
    return this.values.get(key) ?? null;
  }
  async incr(key: string) {
    const next = Number(this.values.get(key) ?? 0) + 1;
    this.values.set(key, String(next));
    return next;
  }
  async expire() {
    return 1;
  }
  async ttl() {
    return 900;
  }
  async del(key: string) {
    this.values.delete(key);
    return 1;
  }
}

function setup(user: object | null) {
  const request = vi.fn();
  const issueSession = vi.fn().mockResolvedValue({ accessToken: 'a' });
  const passwords = new PasswordService(new FakeRedis() as unknown as Redis);
  const auth = new AuthService(
    { request } as unknown as OtpService,
    { issueSession } as unknown as TokenService,
    {} as GoogleService,
    { findByEmail: vi.fn().mockResolvedValue(user) } as unknown as UsersService,
    passwords,
    {} as PrismaService,
  );
  return { auth, request, issueSession, passwords };
}

describe('AuthService.requestCode', () => {
  it('sends no login code to an unregistered email', async () => {
    const { auth, request } = setup(null);

    await expect(
      auth.requestCode('nobody@example.fr', 'login', 'en'),
    ).rejects.toMatchObject({ response: { code: 'ACCOUNT_NOT_FOUND' } });
    expect(request).not.toHaveBeenCalled();
  });

  it('sends a login code to a registered email', async () => {
    const { auth, request } = setup({ id: 'u1' });

    await auth.requestCode('garage@example.fr', 'login', 'fr');
    expect(request).toHaveBeenCalledWith('garage@example.fr', 'login', 'fr');
  });

  it('sends a registration code to a new email', async () => {
    const { auth, request } = setup(null);

    await auth.requestCode('new@example.fr', 'registration', 'fr');
    expect(request).toHaveBeenCalledWith(
      'new@example.fr',
      'registration',
      'fr',
    );
  });

  it('sends no registration code to a registered email', async () => {
    const { auth, request } = setup({ id: 'u1' });

    await expect(
      auth.requestCode('garage@example.fr', 'registration', 'en'),
    ).rejects.toMatchObject({ response: { code: 'EMAIL_ALREADY_USED' } });
    expect(request).not.toHaveBeenCalled();
  });

  it('checkout sends a code to new and registered emails alike', async () => {
    for (const user of [null, { id: 'u1' }]) {
      const { auth, request } = setup(user);

      await auth.requestCode('buyer@example.fr', 'checkout', 'fr');
      // Verified like a registration code: new emails register, known ones
      // are signed in.
      expect(request).toHaveBeenCalledWith(
        'buyer@example.fr',
        'registration',
        'fr',
      );
    }
  });
});

describe('AuthService password login', () => {
  it('Continue asks for the password when the account has one', async () => {
    const passwords = new PasswordService(new FakeRedis() as unknown as Redis);
    const hash = await passwords.hash('Garage#2026');
    const { auth, request } = setup({ id: 'u1', passwordHash: hash });

    await expect(auth.startLogin('garage@example.fr', 'fr')).resolves.toEqual({
      method: 'password',
    });
    expect(request).not.toHaveBeenCalled();
  });

  it('Continue emails a code when there is no password', async () => {
    const { auth, request } = setup({ id: 'u1', passwordHash: null });

    await expect(auth.startLogin('garage@example.fr', 'en')).resolves.toEqual({
      method: 'code',
    });
    expect(request).toHaveBeenCalledWith('garage@example.fr', 'login', 'en');
  });

  it('Continue refuses an unknown email', async () => {
    const { auth } = setup(null);

    await expect(
      auth.startLogin('nobody@example.fr', 'fr'),
    ).rejects.toMatchObject({ response: { code: 'ACCOUNT_NOT_FOUND' } });
  });

  it('logs in with the right password, pauses after 5 wrong ones', async () => {
    const hasher = new PasswordService(new FakeRedis() as unknown as Redis);
    const user = { id: 'u1', passwordHash: await hasher.hash('Garage#2026') };
    const { auth, issueSession } = setup(user);

    await auth.loginWithPassword('garage@example.fr', 'Garage#2026');
    expect(issueSession).toHaveBeenCalledWith(user);

    for (let i = 0; i < 5; i++) {
      await expect(
        auth.loginWithPassword('garage@example.fr', 'wrong'),
      ).rejects.toMatchObject({ response: { code: 'INVALID_CREDENTIALS' } });
    }
    // Paused: even the right password waits.
    await expect(
      auth.loginWithPassword('garage@example.fr', 'Garage#2026'),
    ).rejects.toMatchObject({ response: { code: 'TOO_MANY_ATTEMPTS' } });
  });

  it('a password-less account cannot log in with a password', async () => {
    const { auth } = setup({ id: 'u1', passwordHash: null });

    await expect(
      auth.loginWithPassword('garage@example.fr', 'anything'),
    ).rejects.toMatchObject({ response: { code: 'INVALID_CREDENTIALS' } });
  });
});

describe('AuthService password reset', () => {
  /** A real TokenService on a real JwtService, and one user in "Prisma". */
  async function resetSetup() {
    const config = {
      getOrThrow: (key: string) => `${key}-test-secret-0123456789`,
    } as unknown as ConfigService;
    const user = {
      id: 'u1',
      email: 'garage@example.fr',
      role: 'WORKSHOP',
      passwordHash: null as string | null,
    };
    const prisma = {
      user: {
        findUnique: vi.fn(async () => ({ ...user })),
        findUniqueOrThrow: vi.fn(async () => ({ ...user })),
        updateMany: vi.fn(
          async (args: {
            where: { passwordHash: string | null };
            data: { passwordHash: string };
          }) => {
            if (args.where.passwordHash !== user.passwordHash) {
              return { count: 0 };
            }
            user.passwordHash = args.data.passwordHash;
            return { count: 1 };
          },
        ),
      },
    };
    const tokens = new TokenService(
      new JwtService(),
      prisma as unknown as PrismaService,
      config,
    );
    const issueSession = vi
      .spyOn(tokens, 'issueSession')
      .mockResolvedValue({ accessToken: 'a' } as never);
    const revokeAll = vi.spyOn(tokens, 'revokeAll').mockResolvedValue();
    const verify = vi.fn().mockResolvedValue(undefined);
    const passwords = new PasswordService(new FakeRedis() as unknown as Redis);

    const auth = new AuthService(
      { verify } as unknown as OtpService,
      tokens,
      {} as GoogleService,
      { findByEmail: vi.fn(async () => ({ ...user })) } as unknown as UsersService,
      passwords,
      prisma as unknown as PrismaService,
    );
    return { auth, user, verify, issueSession, revokeAll, passwords };
  }

  it('the code alone changes nothing; the token then sets the password', async () => {
    const { auth, user, verify, issueSession, revokeAll, passwords } =
      await resetSetup();

    const { resetToken } = await auth.verifyResetCode(user.email, '4821');
    expect(verify).toHaveBeenCalledWith(user.email, 'reset', '4821');
    expect(user.passwordHash).toBeNull();
    expect(issueSession).not.toHaveBeenCalled();

    await auth.resetPassword(resetToken, 'Reset#2026');
    await expect(
      passwords.matches('Reset#2026', user.passwordHash!),
    ).resolves.toBe(true);
    expect(revokeAll).toHaveBeenCalledWith('u1');
    expect(issueSession).toHaveBeenCalledOnce();
  });

  it('a wrong code gives no token', async () => {
    const { auth, user, verify } = await resetSetup();
    verify.mockRejectedValueOnce(new Error('INVALID_CODE'));

    await expect(auth.verifyResetCode(user.email, '0000')).rejects.toThrow();
  });

  it('a reset token works once', async () => {
    const { auth, user } = await resetSetup();
    const { resetToken } = await auth.verifyResetCode(user.email, '4821');

    await auth.resetPassword(resetToken, 'Reset#2026');
    await expect(
      auth.resetPassword(resetToken, 'Other#2026'),
    ).rejects.toMatchObject({ response: { code: 'EXPIRED_CODE' } });
  });

  it('refuses a token that is not a reset token', async () => {
    const { auth } = await resetSetup();

    await expect(
      auth.resetPassword('not-a-token', 'Reset#2026'),
    ).rejects.toMatchObject({ response: { code: 'EXPIRED_CODE' } });
  });
});

describe('PasswordService', () => {
  it('stores a salted scrypt hash that only the password matches', async () => {
    const passwords = new PasswordService(new FakeRedis() as unknown as Redis);
    const a = await passwords.hash('Garage#2026');
    const b = await passwords.hash('Garage#2026');

    expect(a).toMatch(/^scrypt\$32768\$8\$1\$/);
    expect(a).not.toContain('Garage');
    expect(a).not.toBe(b);
    await expect(passwords.matches('Garage#2026', a)).resolves.toBe(true);
    await expect(passwords.matches('garage#2026', a)).resolves.toBe(false);
  });
});
