import type { UsersService } from '../users/users.service.js';
import { AuthService } from './auth.service.js';
import type { GoogleService } from './google.service.js';
import type { OtpService } from './otp.service.js';
import type { TokenService } from './token.service.js';

function setup(user: object | null) {
  const request = vi.fn();
  const auth = new AuthService(
    { request } as unknown as OtpService,
    {} as TokenService,
    {} as GoogleService,
    { findByEmail: vi.fn().mockResolvedValue(user) } as unknown as UsersService,
  );
  return { auth, request };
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
    expect(request).toHaveBeenCalledWith('new@example.fr', 'registration', 'fr');
  });
});
