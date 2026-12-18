import { BullModule } from '@nestjs/bullmq';
import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { MediaModule } from '../media/media.module.js';
import { MEDIA_CLEANUP_QUEUE } from '../media/media.types.js';
import {
  WorkshopDocumentsController,
  WorkshopRegistrationDocumentsController,
} from './workshop-documents.controller.js';
import { WorkshopDocumentsService } from './workshop-documents.service.js';

/** The workshop's authorized-person ID. */
@Module({
  imports: [
    AuthModule,
    MediaModule,
    BullModule.registerQueue({ name: MEDIA_CLEANUP_QUEUE }),
  ],
  controllers: [
    WorkshopRegistrationDocumentsController,
    WorkshopDocumentsController,
  ],
  providers: [WorkshopDocumentsService],
})
export class WorkshopsModule {}
