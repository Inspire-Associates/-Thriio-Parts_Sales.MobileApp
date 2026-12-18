import { Processor, WorkerHost } from '@nestjs/bullmq';
import { Logger, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Job } from 'bullmq';
import nodemailer, { type Transporter } from 'nodemailer';
import { MAIL_QUEUE, type VerificationCodeJob } from './mail.types.js';
import { renderVerificationCodeEmail } from './templates/verification-code.template.js';

/**
 * Sends queued emails over SMTP (Gmail in phase 1). Changing provider is
 * only a change of the SMTP_* settings.
 */
@Processor(MAIL_QUEUE)
export class MailProcessor extends WorkerHost implements OnModuleInit {
  private readonly logger = new Logger(MailProcessor.name);
  private readonly transporter: Transporter;
  private readonly from: string;

  constructor(config: ConfigService) {
    super();

    this.from = config.getOrThrow<string>('MAIL_FROM');
    this.transporter = nodemailer.createTransport({
      host: config.getOrThrow<string>('SMTP_HOST'),
      port: Number(config.getOrThrow<string>('SMTP_PORT')),
      secure: config.get<string>('SMTP_SECURE') !== 'false',
      auth: {
        user: config.getOrThrow<string>('SMTP_USER'),
        pass: config.getOrThrow<string>('SMTP_PASS'),
      },
    });
  }

  /** Logs at start-up whether the SMTP login works (wrong app password etc.). */
  onModuleInit() {
    this.transporter
      .verify()
      .then(() => this.logger.log('SMTP connection OK'))
      .catch((error: Error) =>
        this.logger.error(`SMTP connection failed: ${error.message}`),
      );
  }

  async process(job: Job<VerificationCodeJob>) {
    const email = renderVerificationCodeEmail(job.data);

    await this.transporter.sendMail({
      from: this.from,
      to: job.data.to,
      subject: email.subject,
      text: email.text,
      html: email.html,
    });

    // Never log the code itself.
    this.logger.log(`Verification code sent (${job.data.purpose})`);
  }
}
