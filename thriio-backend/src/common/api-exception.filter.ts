import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import type { Response } from 'express';
import type { ApiErrorCode } from './api-error.js';

/** Makes every error look like `{ code, message }`. */
@Catch()
export class ApiExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger('ApiError');

  catch(exception: unknown, host: ArgumentsHost) {
    const response = host.switchToHttp().getResponse<Response>();

    if (!(exception instanceof HttpException)) {
      this.logger.error(exception);
      response
        .status(HttpStatus.INTERNAL_SERVER_ERROR)
        .json({ code: 'INTERNAL', message: 'Something went wrong' });
      return;
    }

    const status = exception.getStatus();
    const body = exception.getResponse();

    if (typeof body === 'object' && body !== null && 'code' in body) {
      response.status(status).json(body);
      return;
    }

    const code: ApiErrorCode =
      status === HttpStatus.TOO_MANY_REQUESTS
        ? 'TOO_MANY_REQUESTS'
        : status === HttpStatus.BAD_REQUEST
          ? 'VALIDATION_FAILED'
          : status === HttpStatus.UNAUTHORIZED
            ? 'INVALID_TOKEN'
            : status === HttpStatus.NOT_FOUND
              ? 'NOT_FOUND'
              : status === HttpStatus.PAYLOAD_TOO_LARGE
                ? 'FILE_TOO_LARGE'
                : 'INTERNAL';

    const message =
      typeof body === 'object' && body !== null && 'message' in body
        ? (body as { message: unknown }).message
        : exception.message;

    response.status(status).json({ code, message });
  }
}
