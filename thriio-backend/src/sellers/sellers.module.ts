import { BullModule } from '@nestjs/bullmq';
import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { AuthModule } from '../auth/auth.module.js';
import { MediaModule } from '../media/media.module.js';
import { MEDIA_CLEANUP_QUEUE } from '../media/media.types.js';
import {
  SellerDocumentFileController,
  SellerRegistrationController,
  SellersController,
} from './sellers.controller.js';
import { SellersService } from './sellers.service.js';

@Module({
  imports: [
    AuthModule,
    MediaModule,
    JwtModule.register({}),
    BullModule.registerQueue({ name: MEDIA_CLEANUP_QUEUE }),
  ],
  controllers: [
    SellerRegistrationController,
    SellersController,
    SellerDocumentFileController,
  ],
  providers: [SellersService],
})
export class SellersModule {}
