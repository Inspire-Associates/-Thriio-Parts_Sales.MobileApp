import {
  CreateBucketCommand,
  DeleteObjectCommand,
  GetObjectCommand,
  HeadBucketCommand,
  NoSuchKey,
  PutObjectCommand,
  S3Client,
} from '@aws-sdk/client-s3';
import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Readable } from 'node:stream';

/**
 * The only place that talks to S3. SeaweedFS in development; Cloudflare R2,
 * AWS S3, etc. in production by changing the S3_* settings.
 */
@Injectable()
export class StorageService implements OnModuleInit {
  private readonly logger = new Logger(StorageService.name);
  private readonly client: S3Client;
  private readonly bucket: string;
  private readonly production: boolean;

  constructor(config: ConfigService) {
    this.production = config.get<string>('NODE_ENV') === 'production';
    const setting = (name: string, devDefault: string) =>
      this.production
        ? config.getOrThrow<string>(name)
        : config.get<string>(name) || devDefault;

    this.bucket = setting('S3_BUCKET', 'thriio');
    this.client = new S3Client({
      endpoint: setting('S3_ENDPOINT', 'http://localhost:8333'),
      region: setting('S3_REGION', 'us-east-1'),
      forcePathStyle: true,
      credentials: {
        accessKeyId: setting('S3_ACCESS_KEY_ID', 'thriio'),
        secretAccessKey: setting('S3_SECRET_ACCESS_KEY', 'thriio-dev-secret'),
      },
      // Not every S3-compatible service supports the newer checksums.
      requestChecksumCalculation: 'WHEN_REQUIRED',
      responseChecksumValidation: 'WHEN_REQUIRED',
    });
  }

  /** Development: create the bucket on first run. Never blocks start-up. */
  onModuleInit() {
    if (this.production) return;
    void this.ensureBucket();
  }

  private async ensureBucket() {
    try {
      await this.client.send(new HeadBucketCommand({ Bucket: this.bucket }));
    } catch {
      try {
        await this.client.send(
          new CreateBucketCommand({ Bucket: this.bucket }),
        );
        this.logger.log(`Created bucket "${this.bucket}"`);
      } catch (error) {
        this.logger.warn(
          `Photo storage is not reachable (docker compose up -d): ${String(error)}`,
        );
      }
    }
  }

  async put(key: string, body: Buffer, contentType: string) {
    await this.client.send(
      new PutObjectCommand({
        Bucket: this.bucket,
        Key: key,
        Body: body,
        ContentType: contentType,
      }),
    );
  }

  /** The object as a stream, or null if there is no such key. */
  async get(key: string): Promise<Readable | null> {
    try {
      const result = await this.client.send(
        new GetObjectCommand({ Bucket: this.bucket, Key: key }),
      );
      return result.Body as Readable;
    } catch (error) {
      if (error instanceof NoSuchKey) return null;
      throw error;
    }
  }

  async delete(key: string) {
    await this.client.send(
      new DeleteObjectCommand({ Bucket: this.bucket, Key: key }),
    );
  }
}
