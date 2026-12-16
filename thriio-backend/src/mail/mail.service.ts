import { InjectQueue } from '@nestjs/bullmq';
import { Injectable } from '@nestjs/common';
import { Queue } from 'bullmq';
import { MAIL_QUEUE, type VerificationCodeJob } from './mail.types.js';

/** Puts emails on the BullMQ queue; MailProcessor sends them. */
@Injectable()
export class MailService {
  constructor(@InjectQueue(MAIL_QUEUE) private readonly queue: Queue) {}

  async sendVerificationCode(job: VerificationCodeJob) {
    await this.queue.add('verification-code', job, {
      attempts: 3,
      backoff: { type: 'exponential', delay: 5_000 },
      removeOnComplete: true,
      // Keep failures a day for debugging, without the code itself lasting.
      removeOnFail: { age: 24 * 3600 },
    });
  }
}
