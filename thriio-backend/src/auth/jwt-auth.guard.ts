import {
  CanActivate,
  ExecutionContext,
  HttpStatus,
  Injectable,
} from '@nestjs/common';
import type { Request } from 'express';
import { apiError } from '../common/api-error.js';
import { TokenService, type AccessPayload } from './token.service.js';

export type AuthedRequest = Request & { auth: AccessPayload };

/** Requires `Authorization: Bearer <access token>`. */
@Injectable()
export class JwtAuthGuard implements CanActivate {
  constructor(private readonly tokens: TokenService) {}

  async canActivate(context: ExecutionContext) {
    const request = context.switchToHttp().getRequest<AuthedRequest>();
    const [scheme, token] = (request.headers.authorization ?? '').split(' ');

    if (scheme !== 'Bearer' || !token) {
      throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    }

    request.auth = await this.tokens.verifyAccess(token);
    return true;
  }
}
