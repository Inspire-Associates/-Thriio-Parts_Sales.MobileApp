import { Body, Controller, HttpCode, HttpStatus, Post } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { AuthService } from './auth.service.js';
import { RequestCodeDto, VerifyCodeDto } from './dto/email.dto.js';
import { RegisterWorkshopDto } from './dto/register-workshop.dto.js';
import {
  GoogleLoginDto,
  RefreshDto,
  RegisterSocialDto,
} from './dto/social.dto.js';
import { TokenService } from './token.service.js';

/**
 * Passwordless auth. Every error body is `{ code, message }`
 * (see common/api-error.ts).
 */
@Controller('auth')
export class AuthController {
  constructor(
    private readonly auth: AuthService,
    private readonly tokens: TokenService,
  ) {}

  /**
   * Emails a 6-digit code. For `login`, an email with no account gets
   * ACCOUNT_NOT_FOUND and no code is sent.
   */
  @Post('otp/request')
  @HttpCode(HttpStatus.NO_CONTENT)
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  async requestCode(@Body() body: RequestCodeDto) {
    await this.auth.requestCode(body.email, body.purpose, body.locale ?? 'fr');
  }

  /** Login with the code -> session. */
  @Post('otp/verify')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  verifyLoginCode(@Body() body: VerifyCodeDto) {
    return this.auth.loginWithCode(body.email, body.code);
  }

  /** Registration step 2 -> onboarding token, or a session if it exists. */
  @Post('register/otp/verify')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  verifyRegistrationCode(@Body() body: VerifyCodeDto) {
    return this.auth.verifyRegistrationCode(body.email, body.code);
  }

  /** "Continue with Google" on the login screen. */
  @Post('google')
  @HttpCode(HttpStatus.OK)
  loginWithGoogle(@Body() body: GoogleLoginDto) {
    return this.auth.loginWithGoogle(body.idToken);
  }

  /** "Continue with Google" on registration step 1. */
  @Post('register/social')
  @HttpCode(HttpStatus.OK)
  registerSocial(@Body() body: RegisterSocialDto) {
    return this.auth.registerWithGoogle(body.idToken);
  }

  @Post('register/workshop')
  @HttpCode(HttpStatus.CREATED)
  registerWorkshop(@Body() body: RegisterWorkshopDto) {
    return this.auth.registerWorkshop(body);
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  refresh(@Body() body: RefreshDto) {
    return this.tokens.refresh(body.refreshToken);
  }

  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  async logout(@Body() body: RefreshDto) {
    await this.tokens.revoke(body.refreshToken);
  }
}
