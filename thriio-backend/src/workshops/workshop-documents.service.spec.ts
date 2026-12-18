import type { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import type { Queue } from 'bullmq';
import { TokenService } from '../auth/token.service.js';
import { MediaCleanupProcessor } from '../media/media-cleanup.processor.js';
import type { DeleteObjectJob } from '../media/media.types.js';
import type { StorageService } from '../media/storage.service.js';
import type { PrismaService } from '../prisma/prisma.service.js';
import { WorkshopDocumentsService } from './workshop-documents.service.js';

const PDF = Buffer.from('%PDF-1.7\n%test document\n');

function setup() {
  const config = {
    getOrThrow: (key: string) => `${key}-test-secret-0123456789`,
  } as unknown as ConfigService;
  const tokens = new TokenService(
    new JwtService(),
    {} as PrismaService,
    config,
  );
  const put = vi.fn().mockResolvedValue(undefined);
  const add = vi.fn().mockResolvedValue(undefined);
  const update = vi.fn().mockResolvedValue({});
  const findUnique = vi.fn();
  const service = new WorkshopDocumentsService(
    { workshopProfile: { findUnique, update } } as unknown as PrismaService,
    { put } as unknown as StorageService,
    tokens,
    { add } as unknown as Queue<DeleteObjectJob>,
  );
  return { service, tokens, put, add, update, findUnique };
}

describe('WorkshopDocumentsService', () => {
  it('registration: stores the ID and returns a token for that email', async () => {
    const { service, tokens, put, add } = setup();
    const verification = await tokens.onboardingToken('garage@example.fr');

    const result = await service.uploadForRegistration(verification, {
      buffer: PDF,
      originalname: '../../Carte identité.pdf',
    });

    expect(result).toMatchObject({
      fileName: 'Carte identité.pdf',
      contentType: 'application/pdf',
      size: PDF.length,
    });
    const [key] = put.mock.calls[0] as [string];
    expect(key).toMatch(/^workshop-ids\/pending\/[0-9a-f]{32}\/.+\.pdf$/);
    expect(key).not.toContain('garage');
    // Deleted later unless "Create Account" uses it.
    expect(add).toHaveBeenCalledWith(
      'delete-unless-used',
      { key },
      expect.objectContaining({ delay: 2 * 60 * 60 * 1000 }),
    );

    const file = await tokens.readAuthorizedIdToken(
      result.authorizedIdToken,
      'garage@example.fr',
    );
    expect(file.key).toBe(key);

    // Another email can't use it.
    await expect(
      tokens.readAuthorizedIdToken(result.authorizedIdToken, 'other@example.fr'),
    ).rejects.toMatchObject({ response: { code: 'AUTHORIZED_ID_REQUIRED' } });
  });

  it('refuses a file that is not a PDF, JPG or PNG', async () => {
    const { service, tokens, put } = setup();
    const verification = await tokens.onboardingToken('garage@example.fr');

    await expect(
      service.uploadForRegistration(verification, {
        buffer: Buffer.from('MZ not a document'),
      }),
    ).rejects.toMatchObject({ response: { code: 'INVALID_FILE' } });
    expect(put).not.toHaveBeenCalled();
  });

  it('needs a verified email', async () => {
    const { service } = setup();

    await expect(
      service.uploadForRegistration('nope', { buffer: PDF }),
    ).rejects.toMatchObject({ response: { code: 'INVALID_TOKEN' } });
  });

  it('signed in: replacing deletes the previous file', async () => {
    const { service, add, update, findUnique } = setup();
    findUnique.mockResolvedValue({ authorizedIdKey: 'workshop-ids/u1/old.pdf' });

    const summary = await service.replace('u1', { buffer: PDF });

    expect(summary.status).toBe('PENDING');
    expect(update).toHaveBeenCalledWith(
      expect.objectContaining({
        where: { userId: 'u1' },
        data: expect.objectContaining({ authorizedIdStatus: 'PENDING' }),
      }),
    );
    expect(add).toHaveBeenCalledWith(
      'delete',
      { key: 'workshop-ids/u1/old.pdf' },
      expect.anything(),
    );
  });
});

describe('MediaCleanupProcessor', () => {
  function processor(used: number) {
    const remove = vi.fn().mockResolvedValue(undefined);
    const instance = new MediaCleanupProcessor(
      { delete: remove } as unknown as StorageService,
      {
        workshopProfile: { count: vi.fn().mockResolvedValue(used) },
      } as unknown as PrismaService,
    );
    return { instance, remove };
  }

  const job = (name: string) =>
    ({ name, data: { key: 'k' } }) as Parameters<
      MediaCleanupProcessor['process']
    >[0];

  it('keeps an uploaded ID that a workshop now uses', async () => {
    const { instance, remove } = processor(1);
    await instance.process(job('delete-unless-used'));
    expect(remove).not.toHaveBeenCalled();
  });

  it('deletes an abandoned upload, and plain deletes always', async () => {
    const unused = processor(0);
    await unused.instance.process(job('delete-unless-used'));
    expect(unused.remove).toHaveBeenCalledWith('k');

    const plain = processor(1);
    await plain.instance.process(job('delete'));
    expect(plain.remove).toHaveBeenCalledWith('k');
  });
});
