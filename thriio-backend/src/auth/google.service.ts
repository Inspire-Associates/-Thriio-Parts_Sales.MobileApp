import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { OAuth2Client } from 'google-auth-library';
import { apiError } from '../common/api-error.js';

export interface VerifiedSocialIdentity {
  provider: 'GOOGLE';
  subject: string;
  email: string;
  fullName: string;
}

/**
 * Checks a Google ID token from the app: Google's signature, expiry, that it
 * was issued for one of our client IDs, and that the email is verified.
 */
@Injectable()
export class GoogleService {
  private readonly logger = new Logger(GoogleService.name);
  private readonly client = new OAuth2Client();
  private readonly audiences: string[];

  constructor(config: ConfigService) {
    this.audiences = (config.get<string>('GOOGLE_CLIENT_IDS') ?? '')
      .split(',')
      .map((id) => id.trim())
      .filter(Boolean);
  }

  async verify(idToken: string): Promise<VerifiedSocialIdentity> {
    if (this.audiences.length === 0) {
      throw apiError(
        HttpStatus.SERVICE_UNAVAILABLE,
        'PROVIDER_NOT_CONFIGURED',
        'Google sign-in is not configured on the server',
      );
    }

    let payload;
    try {
      const ticket = await this.client.verifyIdToken({
        idToken,
        audience: this.audiences,
      });
      payload = ticket.getPayload();
    } catch (error) {
      this.logger.warn(`Rejected Google token: ${(error as Error).message}`);
      throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    }

    if (!payload?.email || payload.email_verified !== true) {
      throw apiError(HttpStatus.UNAUTHORIZED, 'EMAIL_NOT_VERIFIED');
    }

    return {
      provider: 'GOOGLE',
      subject: payload.sub,
      email: payload.email.toLowerCase(),
      fullName: payload.name ?? '',
    };
  }
}
