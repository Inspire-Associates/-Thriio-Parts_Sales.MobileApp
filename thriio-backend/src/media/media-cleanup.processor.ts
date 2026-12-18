import { Processor, WorkerHost } from '@nestjs/bullmq';
import type { Job } from 'bullmq';
import { PrismaService } from '../prisma/prisma.service.js';
import { MEDIA_CLEANUP_QUEUE, type DeleteObjectJob } from './media.types.js';
import { StorageService } from './storage.service.js';

/**
 * Deletes files that were replaced or removed. `delete-unless-used` jobs
 * (an ID uploaded during a workshop registration) keep the file if the
 * registration was finished and the workshop now points to it.
 */
@Processor(MEDIA_CLEANUP_QUEUE)
export class MediaCleanupProcessor extends WorkerHost {
  constructor(
    private readonly storage: StorageService,
    private readonly prisma: PrismaService,
  ) {
    super();
  }

  async process(job: Job<DeleteObjectJob>) {
    if (job.name === 'delete-unless-used') {
      const used = await this.prisma.workshopProfile.count({
        where: { authorizedIdKey: job.data.key },
      });
      if (used > 0) return;
    }
    await this.storage.delete(job.data.key);
  }
}
