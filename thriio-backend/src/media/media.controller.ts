import {
  Controller,
  Delete,
  Get,
  Header,
  HttpCode,
  HttpStatus,
  Param,
  Put,
  Req,
  StreamableFile,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { SkipThrottle, Throttle } from '@nestjs/throttler';
import { JwtAuthGuard, type AuthedRequest } from '../auth/jwt-auth.guard.js';
import { apiError } from '../common/api-error.js';
import { MediaService } from './media.service.js';
import type { ImageKind } from './media.types.js';
import { StorageService } from './storage.service.js';

/** What multer's memory storage gives us. */
interface UploadedImage {
  buffer: Buffer;
}

const upload = FileInterceptor('file', {
  limits: { fileSize: 8 * 1024 * 1024, files: 1, fields: 0 },
});

/** Upload and removal of the signed-in user's own photos. */
@Controller('users/me')
@UseGuards(JwtAuthGuard)
export class UserImagesController {
  constructor(private readonly media: MediaService) {}

  @Put('avatar')
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @UseInterceptors(upload)
  putAvatar(
    @Req() request: AuthedRequest,
    @UploadedFile() file?: UploadedImage,
  ) {
    return this.replace(request, 'avatar', file);
  }

  @Delete('avatar')
  @HttpCode(HttpStatus.NO_CONTENT)
  deleteAvatar(@Req() request: AuthedRequest) {
    return this.media.remove(request.auth.sub, 'avatar');
  }

  @Put('workshop/logo')
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  @UseInterceptors(upload)
  putLogo(@Req() request: AuthedRequest, @UploadedFile() file?: UploadedImage) {
    return this.replace(request, 'logo', file);
  }

  @Delete('workshop/logo')
  @HttpCode(HttpStatus.NO_CONTENT)
  deleteLogo(@Req() request: AuthedRequest) {
    return this.media.remove(request.auth.sub, 'logo');
  }

  private replace(
    request: AuthedRequest,
    kind: ImageKind,
    file?: UploadedImage,
  ) {
    if (!file) {
      throw apiError(
        HttpStatus.BAD_REQUEST,
        'INVALID_IMAGE',
        'Attach the image as "file"',
      );
    }
    return this.media.replace(request.auth.sub, kind, file.buffer);
  }
}

/**
 * Serves stored photos. Public: names are random UUIDs, and a new photo
 * always gets a new name, so responses can be cached forever.
 */
@Controller('media')
@SkipThrottle()
export class MediaController {
  constructor(private readonly storage: StorageService) {}

  @Get(':folder/:file')
  @Header('X-Content-Type-Options', 'nosniff')
  async get(@Param('folder') folder: string, @Param('file') file: string) {
    if (
      !/^(avatars|logos)$/.test(folder) ||
      !/^[0-9a-f-]{36}\.webp$/.test(file)
    ) {
      throw apiError(HttpStatus.NOT_FOUND, 'NOT_FOUND');
    }

    const stream = await this.storage.get(`${folder}/${file}`);
    if (!stream) throw apiError(HttpStatus.NOT_FOUND, 'NOT_FOUND');

    return new StreamableFile(stream, { type: 'image/webp' });
  }
}
