import {
  HttpStatus,
  ValidationPipe,
  type ValidationError,
} from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { AppModule, ObserveInstrument } from './app.module.js';
import { apiError } from './common/api-error.js';
import { ApiExceptionFilter } from './common/api-exception.filter.js';

/** `billingAddress.postalCode: [postalCodeForCountry]`, nested included. */
function flattenValidationErrors(errors: ValidationError[], parent = '') {
  return errors.flatMap((error): { field: string; rules: string[] }[] => {
    const field = parent ? `${parent}.${error.property}` : error.property;
    const own = error.constraints
      ? [{ field, rules: Object.keys(error.constraints) }]
      : [];
    return [...own, ...flattenValidationErrors(error.children ?? [], field)];
  });
}

async function bootstrap() {
  const app = await NestFactory.create(AppModule, {
    instrument: ObserveInstrument,
  });

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      forbidNonWhitelisted: true,
      transform: true,
      exceptionFactory: (errors) =>
        apiError(
          HttpStatus.BAD_REQUEST,
          'VALIDATION_FAILED',
          'Some fields are invalid',
          flattenValidationErrors(errors),
        ),
    }),
  );
  app.useGlobalFilters(new ApiExceptionFilter());
  app.enableShutdownHooks();

  // 0.0.0.0 so a phone on the same Wi-Fi can reach the dev server.
  await app.listen(Number(process.env.PORT ?? 3000), '0.0.0.0');
}

await bootstrap();
