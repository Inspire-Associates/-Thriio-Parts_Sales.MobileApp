import { BullModule } from '@nestjs/bullmq';
import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module.js';
import { MediaCleanupProcessor } from './media-cleanup.processor.js';
import { MediaController, UserImagesController } from './media.controller.js';
import { MediaService } from './media.service.js';
import { MEDIA_CLEANUP_QUEUE } from './media.types.js';
import { StorageService } from './storage.service.js';

@Module({
  imports: [
    AuthModule,
    BullModule.registerQueue({ name: MEDIA_CLEANUP_QUEUE }),
  ],
  controllers: [UserImagesController, MediaController],
  providers: [MediaService, StorageService, MediaCleanupProcessor],
  exports: [StorageService],
})
export class MediaModule {}
