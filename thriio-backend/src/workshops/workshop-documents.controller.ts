import {
  Controller,
  Headers,
  HttpStatus,
  Put,
  Req,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { Throttle } from '@nestjs/throttler';
import { JwtAuthGuard, type AuthedRequest } from '../auth/jwt-auth.guard.js';
import { apiError } from '../common/api-error.js';
import { MAX_DOCUMENT_BYTES } from '../media/document-file.js';
import {
  WorkshopDocumentsService,
  type UploadedFile as UploadedDocument,
} from './workshop-documents.service.js';

const upload = FileInterceptor('file', {
  limits: { fileSize: MAX_DOCUMENT_BYTES, files: 1, fields: 0 },
});

function requireFile(file?: UploadedDocument): UploadedDocument {
  if (!file) {
    throw apiError(
      HttpStatus.BAD_REQUEST,
      'INVALID_FILE',
      'Attach the file as "file"',
    );
  }
  return file;
}

/**
 * Workshop registration, before "Create Account": the authorized person's
 * ID (PDF, JPG or PNG under 10 MB). The verified-email token goes in the
 * `X-Verification-Token` header; the answer's `authorizedIdToken` goes in
 * the registration.
 */
@Controller('auth/register/workshop')
export class WorkshopRegistrationDocumentsController {
  constructor(private readonly documents: WorkshopDocumentsService) {}

  @Put('authorized-id')
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @UseInterceptors(upload)
  uploadAuthorizedId(
    @Headers('x-verification-token') token: string | undefined,
    @UploadedFile() file?: UploadedDocument,
  ) {
    if (!token) throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    return this.documents.uploadForRegistration(token, requireFile(file));
  }
}

/** The signed-in workshop adds or replaces its authorized person's ID. */
@Controller('users/me/workshop')
@UseGuards(JwtAuthGuard)
export class WorkshopDocumentsController {
  constructor(private readonly documents: WorkshopDocumentsService) {}

  @Put('authorized-id')
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @UseInterceptors(upload)
  replaceAuthorizedId(
    @Req() request: AuthedRequest,
    @UploadedFile() file?: UploadedDocument,
  ) {
    return this.documents.replace(request.auth.sub, requireFile(file));
  }
}
