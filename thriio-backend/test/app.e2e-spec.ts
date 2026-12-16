import { Test, TestingModule } from '@nestjs/testing';
import { INestApplication } from '@nestjs/common';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { AppModule } from './../src/app.module.js';

// Needs PostgreSQL + Redis running: docker compose up -d
describe('API (e2e)', () => {
  let app: INestApplication<App>;

  beforeEach(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleFixture.createNestApplication();
    await app.init();
  });

  it('GET /health', () => {
    return request(app.getHttpServer())
      .get('/health')
      .expect(200)
      .expect({ status: 'ok' });
  });

  it('rejects a bad email with a { code } body', () => {
    return request(app.getHttpServer())
      .post('/auth/otp/request')
      .send({ email: 'not-an-email', purpose: 'login' })
      .expect(400)
      .expect((res) => expect(res.body.code).toBe('VALIDATION_FAILED'));
  });

  afterEach(async () => {
    await app.close();
  });
});
