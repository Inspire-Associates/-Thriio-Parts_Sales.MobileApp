import { InjectQueue } from '@nestjs/bullmq';
import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import type { Queue } from 'bullmq';
import { createHash, randomUUID } from 'node:crypto';
import {
  TokenService,
  AUTHORIZED_ID_TTL_SECONDS,
  type UploadedAuthorizedId,
} from '../auth/token.service.js';
import { apiError } from '../common/api-error.js';
import {
  checkDocumentFile,
  cleanDocumentFileName,
} from '../media/document-file.js';
import {
  MEDIA_CLEANUP_QUEUE,
  type DeleteObjectJob,
} from '../media/media.types.js';
import { StorageService } from '../media/storage.service.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { authorizedIdColumns, authorizedIdSummary } from './authorized-id.js';

export interface UploadedFile {
  buffer: Buffer;
  originalname?: string;
}

/**
 * The ID of the person authorized to buy for a workshop. Like the seller
 * documents it lives in private S3 storage, never the public /media route.
 *
 * At registration the account doesn't exist yet: the file is uploaded with
 * the verified-email token and the answer is a short-lived token that
 * "Create Account" sends back. A file whose registration never finishes
 * is deleted by the cleanup job.
 */
@Injectable()
export class WorkshopDocumentsService {
  private readonly logger = new Logger(WorkshopDocumentsService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly storage: StorageService,
    private readonly tokens: TokenService,
    @InjectQueue(MEDIA_CLEANUP_QUEUE)
    private readonly cleanup: Queue<DeleteObjectJob>,
  ) {}

  /** Registration: stores the file for the email the token verified. */
  async uploadForRegistration(verificationToken: string, file: UploadedFile) {
    const claims = await this.tokens.readOnboardingToken(verificationToken);
    // The folder name doesn't reveal the email.
    const folder = createHash('sha256')
      .update(claims.email)
      .digest('hex')
      .slice(0, 32);

    const stored = await this.store(`workshop-ids/pending/${folder}`, file);

    // Kept if "Create Account" uses it, deleted otherwise.
    await this.queueDelete(stored.key, {
      unlessUsed: true,
      delay: AUTHORIZED_ID_TTL_SECONDS * 2 * 1000,
    });

    return {
      authorizedIdToken: await this.tokens.authorizedIdToken(
        claims.email,
        stored,
      ),
      fileName: stored.fileName,
      contentType: stored.contentType,
      size: stored.size,
    };
  }

  /** Signed in: adds or replaces the workshop's authorized ID. */
  async replace(userId: string, file: UploadedFile) {
    const workshop = await this.prisma.workshopProfile.findUnique({
      where: { userId },
      select: { authorizedIdKey: true },
    });
    if (!workshop) {
      throw apiError(
        HttpStatus.NOT_FOUND,
        'NOT_FOUND',
        'This account has no workshop',
      );
    }

    const stored = await this.store(`workshop-ids/${userId}`, file);
    try {
      await this.prisma.workshopProfile.update({
        where: { userId },
        data: authorizedIdColumns(stored),
      });
    } catch (error) {
      await this.queueDelete(stored.key);
      throw error;
    }

    if (workshop.authorizedIdKey) {
      await this.queueDelete(workshop.authorizedIdKey);
    }
    return authorizedIdSummary(stored);
  }

  private async store(
    folder: string,
    file: UploadedFile,
  ): Promise<UploadedAuthorizedId> {
    const { body, contentType, extension } = await checkDocumentFile(
      file.buffer,
    );
    const key = `${folder}/${randomUUID()}.${extension}`;
    await this.storage.put(key, body, contentType);

    return {
      key,
      fileName: cleanDocumentFileName(file.originalname, extension),
      contentType,
      size: body.length,
    };
  }

  private async queueDelete(
    key: string,
    options: { unlessUsed?: boolean; delay?: number } = {},
  ) {
    try {
      await this.cleanup.add(
        options.unlessUsed ? 'delete-unless-used' : 'delete',
        { key },
        {
          delay: options.delay,
          attempts: 5,
          backoff: { type: 'exponential', delay: 5_000 },
          removeOnComplete: true,
          removeOnFail: 1000,
        },
      );
    } catch (error) {
      this.logger.error(`Could not queue deletion of ${key}: ${String(error)}`);
    }
  }
}
