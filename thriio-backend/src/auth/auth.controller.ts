import {
  Body,
  Controller,
  HttpCode,
  HttpStatus,
  Post,
  Put,
  Req,
  UseGuards,
} from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { AuthService } from './auth.service.js';
import { RequestCodeDto, VerifyCodeDto } from './dto/email.dto.js';
import {
  ForgotPasswordDto,
  LoginStartDto,
  PasswordLoginDto,
  ResetPasswordDto,
  SetPasswordDto,
  VerifyResetCodeDto,
} from './dto/password.dto.js';
import { JwtAuthGuard, type AuthedRequest } from './jwt-auth.guard.js';
import { RegisterPersonalDto } from './dto/register-personal.dto.js';
import { RegisterWorkshopDto } from './dto/register-workshop.dto.js';
import {
  GoogleLoginDto,
  RefreshDto,
  RegisterSocialDto,
} from './dto/social.dto.js';
import { TokenService } from './token.service.js';

/**
 * Email code, Google, and an optional password. Every error body is `{ code, message }`
 * (see common/api-error.ts).
 */
@Controller('auth')
export class AuthController {
  constructor(
    private readonly auth: AuthService,
    private readonly tokens: TokenService,
  ) {}

  /**
   * Emails a 4-digit code. For `login`, an email with no account gets
   * ACCOUNT_NOT_FOUND and no code is sent.
   */
  @Post('otp/request')
  @HttpCode(HttpStatus.NO_CONTENT)
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  async requestCode(@Body() body: RequestCodeDto) {
    await this.auth.requestCode(body.email, body.purpose, body.locale ?? 'fr');
  }

  /**
   * Login "Continue". `{ method: 'password' }`: ask for the password.
   * `{ method: 'code' }`: a login code was just emailed.
   */
  @Post('login/start')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  startLogin(@Body() body: LoginStartDto) {
    return this.auth.startLogin(body.email, body.locale ?? 'fr');
  }

  @Post('password/login')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  loginWithPassword(@Body() body: PasswordLoginDto) {
    return this.auth.loginWithPassword(body.email, body.password);
  }

  /** Emails a 4-digit reset code. */
  @Post('password/forgot')
  @HttpCode(HttpStatus.NO_CONTENT)
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  async forgotPassword(@Body() body: ForgotPasswordDto) {
    await this.auth.forgotPassword(body.email, body.locale ?? 'fr');
  }

  /** Reset code -> `{ resetToken }` for the new-password screen. */
  @Post('password/reset/verify')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  verifyResetCode(@Body() body: VerifyResetCodeDto) {
    return this.auth.verifyResetCode(body.email, body.code);
  }

  /** Reset token + new password -> session; other devices are logged out. */
  @Post('password/reset')
  @HttpCode(HttpStatus.OK)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  resetPassword(@Body() body: ResetPasswordDto) {
    return this.auth.resetPassword(body.resetToken, body.newPassword);
  }

  /** Signed in: create a password, or change it (needs the current one). */
  @Put('password')
  @HttpCode(HttpStatus.NO_CONTENT)
  @UseGuards(JwtAuthGuard)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  async setPassword(
    @Req() request: AuthedRequest,
    @Body() body: SetPasswordDto,
  ) {
    await this.auth.setPassword(
      request.auth.sub,
      body.newPassword,
      body.currentPassword,
    );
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

  @Post('register/personal')
  @HttpCode(HttpStatus.CREATED)
  registerPersonal(@Body() body: RegisterPersonalDto) {
    return this.auth.registerPersonal(body);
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
