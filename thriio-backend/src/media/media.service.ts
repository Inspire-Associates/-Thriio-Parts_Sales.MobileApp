import { InjectQueue } from '@nestjs/bullmq';
import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import type { Queue } from 'bullmq';
import { randomUUID } from 'node:crypto';
import sharp from 'sharp';
import { apiError } from '../common/api-error.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { mediaUrl } from './media-url.js';
import {
  IMAGE_FOLDERS,
  MEDIA_CLEANUP_QUEUE,
  type DeleteObjectJob,
  type ImageKind,
} from './media.types.js';
import { StorageService } from './storage.service.js';

const SIZE = 512;
const ALLOWED_FORMATS = new Set(['jpeg', 'png', 'webp']);

function invalidImage() {
  return apiError(
    HttpStatus.BAD_REQUEST,
    'INVALID_IMAGE',
    'Send a JPEG, PNG or WebP image',
  );
}

/**
 * Profile photos and workshop logos. The file goes to S3, its key to
 * PostgreSQL, and files that are no longer used are deleted by a BullMQ job
 * (stored in Redis, retried if storage is down).
 */
@Injectable()
export class MediaService {
  private readonly logger = new Logger(MediaService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly storage: StorageService,
    @InjectQueue(MEDIA_CLEANUP_QUEUE)
    private readonly cleanup: Queue<DeleteObjectJob>,
  ) {}

  async replace(userId: string, kind: ImageKind, file: Buffer) {
    // Before processing anything: a logo needs a workshop to belong to.
    await this.currentKey(userId, kind);

    const image = await this.normalize(file, kind);
    const key = `${IMAGE_FOLDERS[kind]}/${randomUUID()}.webp`;
    await this.storage.put(key, image, 'image/webp');

    let previous: string | null;
    try {
      previous = await this.currentKey(userId, kind);
      await this.saveKey(userId, kind, key);
    } catch (error) {
      await this.scheduleDelete(key);
      throw error;
    }

    if (previous) await this.scheduleDelete(previous);
    return { url: mediaUrl(key) };
  }

  async remove(userId: string, kind: ImageKind) {
    const previous = await this.currentKey(userId, kind);
    if (!previous) return;

    await this.saveKey(userId, kind, null);
    await this.scheduleDelete(previous);
  }

  /**
   * Decodes the upload and writes a new file, so only real images are
   * stored and EXIF data (GPS position, phone model) is dropped. The type
   * is read from the bytes, not from the file name or Content-Type.
   */
  private async normalize(file: Buffer, kind: ImageKind) {
    try {
      const input = sharp(file, { limitInputPixels: 40_000_000 });
      const { format } = await input.metadata();
      if (!format || !ALLOWED_FORMATS.has(format)) throw invalidImage();

      return await input
        .rotate() // apply the camera orientation before EXIF is dropped
        .resize(
          SIZE,
          SIZE,
          kind === 'avatar'
            ? { fit: 'cover' }
            : { fit: 'inside', withoutEnlargement: true },
        )
        .webp({ quality: 82 })
        .toBuffer();
    } catch {
      throw invalidImage();
    }
  }

  private async currentKey(userId: string, kind: ImageKind) {
    if (kind === 'avatar') {
      const user = await this.prisma.user.findUnique({
        where: { id: userId },
        select: { avatarKey: true },
      });
      if (!user) throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
      return user.avatarKey;
    }

    const workshop = await this.prisma.workshopProfile.findUnique({
      where: { userId },
      select: { logoKey: true },
    });
    if (!workshop) {
      throw apiError(
        HttpStatus.NOT_FOUND,
        'NOT_FOUND',
        'This account has no workshop',
      );
    }
    return workshop.logoKey;
  }

  private async saveKey(userId: string, kind: ImageKind, key: string | null) {
    if (kind === 'avatar') {
      await this.prisma.user.update({
        where: { id: userId },
        data: { avatarKey: key },
      });
    } else {
      await this.prisma.workshopProfile.update({
        where: { userId },
        data: { logoKey: key },
      });
    }
  }

  private async scheduleDelete(key: string) {
    try {
      await this.cleanup.add(
        'delete',
        { key },
        {
          attempts: 5,
          backoff: { type: 'exponential', delay: 5_000 },
          removeOnComplete: true,
          removeOnFail: 1000,
        },
      );
    } catch (error) {
      // An orphaned file is not a reason to fail the user's request.
      this.logger.error(`Could not queue deletion of ${key}: ${String(error)}`);
    }
  }
}
