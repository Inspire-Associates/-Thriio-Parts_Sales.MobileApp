# Thriio – Email code + Google / Apple sign-in: integration guide

> **Status (2026-12-15):** email codes and Google sign-in are built.
> Apple sign-in is not built yet.
>
> **Backend:** `../Thriio-Backend` (see its `README.md`).
>
> **App:**
> - `lib/core/config/app_config.dart`
> - `lib/core/network/api_client.dart`
> - `lib/core/security/secure_token_storage.dart`
> - `lib/features/common/auth/data/services/google_auth_service.dart`
> - `lib/features/common/auth/data/repositories/http_auth_repository.dart`
>
> The code below is the original plan. Where it differs from the files
> above, the files are correct.

Phase 1 sends email through **Gmail SMTP**. Later the client's email
provider replaces it by changing only the SMTP settings in `.env`.

The Flutter app never talks to Gmail, PostgreSQL or Redis directly. It only
calls the NestJS API.

```
Flutter app ──HTTPS──▶ NestJS API ──▶ PostgreSQL  (users, workshops, sessions)
                           │     ──▶ Redis       (codes, resend lock, rate limits)
                           │     ──▶ BullMQ queue "mail"
                           │                 └──▶ Mail worker ──SMTP──▶ smtp.gmail.com ──▶ inbox
                           ├──▶ Google (verify ID token)
                           └──▶ Apple  (verify identity token)
```

---

## Part A – Workflows

### A1. Login with an email code

| # | App | API |
|---|-----|-----|
| 1 | The user types an email and taps **Continue**. | |
| 2 | The app sends `POST /auth/otp/request {email, purpose:"login"}`. | The API checks the rate limit and the 2-minute resend lock, then creates a 6-digit code. It stores a hash of the code in Redis (valid 5 min, 0 attempts) and queues the email. It always replies `204`, even for unknown emails. |
| 3 | The app shows **Verify Your Email** with a 02:00 countdown. | The worker sends the email through Gmail SMTP. |
| 4 | The user types the code. | |
| 5 | The app sends `POST /auth/otp/verify {email, code}`. | The API compares the hashes (at most 5 tries) and deletes the code once it matches. It looks up the user: if found, it returns `{accessToken, refreshToken, user}`; if not, it returns `404 ACCOUNT_NOT_FOUND`. |
| 6 | The app stores the tokens in secure storage and opens Home. | |

### A2. Workshop registration (email verified early)

1. **Step 1 (Account):** the app sends `POST /auth/otp/request {email, purpose:"registration"}`.
2. **Step 2 (Verify):** the app sends `POST /auth/register/otp/verify {email, code}`. The API answers in one of two ways:
   - The email is free: `{status:"available", onboardingToken}`. This is a JWT valid for 30 min.
   - The email already has an account: `{status:"accountExists", accessToken, refreshToken}`. The app shows the "You already have an account" dialog, and **Log In** uses these tokens.
3. **Steps 3–4:** the app sends `POST /auth/register/workshop {..., verificationToken: onboardingToken}`. The API creates the user, the workshop profile and the addresses in one transaction and returns tokens, so the user is signed in.

### A3. Continue with Google / Apple

**Login screen:**
1. The native Google or Apple sheet opens and returns an **ID token**.
2. The app sends `POST /auth/google {idToken}` or `POST /auth/apple {identityToken, rawNonce}`.
3. The API checks the token's signature, audience, issuer and expiry, and that the email is verified. It looks up the user by provider ID, then by email.
   - Found: it returns tokens.
   - Not found: it returns `404 ACCOUNT_NOT_FOUND`.

**Registration, step 1:**
1. The native sheet returns the token.
2. The app sends `POST /auth/register/social {provider, idToken, rawNonce?, fullName?}`.
3. The API returns `{status, email, fullName, onboardingToken}`. No email code is needed because Google or Apple already verified the email. The app fills in the name and email and goes straight to the Workshop step.

---

## Part B – Gmail SMTP configuration

1. Create a **dedicated** Gmail account for the app, for example `thriio.noreply@gmail.com`. Don't use a personal account.
2. Turn on **Google Account → Security → 2-Step Verification**. App passwords need it.
3. Go to **Google Account → Security → App passwords** (https://myaccount.google.com/apppasswords) and create one named `thriio-api`. Copy the 16-character password.
4. Put the settings in the backend `.env` (see C2). Never put them in the Flutter app.

| Setting | Value |
|---|---|
| Host | `smtp.gmail.com` |
| Port | `465` (SSL, `secure: true`) or `587` (STARTTLS, `secure: false`) |
| User | The Gmail address |
| Password | The 16-character app password, without spaces |
| From | Must be the same Gmail address, e.g. `"Thriio" <thriio.noreply@gmail.com>` |

**Gmail limits.** It's fine for development and pilots, not for production:
- It allows about **500 recipients a day**.
- The sender is `@gmail.com`, so codes are more likely to land in spam.
- You can't set up SPF or DKIM for your own domain.

To switch later, change `SMTP_HOST`, `SMTP_PORT`, `SMTP_USER`, `SMTP_PASS` and `MAIL_FROM`. No code changes.

---

## Part C – Backend (NestJS) step by step

### C1. Create the project and install packages

```bash
npm i -g @nestjs/cli
nest new thriio-api
cd thriio-api

npm i @nestjs/config @nestjs/jwt @nestjs/throttler @nestjs/bullmq bullmq ioredis \
      nodemailer @prisma/client class-validator class-transformer \
      google-auth-library jose
npm i -D prisma @types/nodemailer
npx prisma init
```

### C2. `.env`

```dotenv
NODE_ENV=development
PORT=3000

DATABASE_URL=postgresql://thriio:thriio@localhost:5432/thriio
REDIS_URL=redis://localhost:6379

# JWT
JWT_ACCESS_SECRET=change-me-long-random
JWT_ONBOARDING_SECRET=change-me-another-long-random
OTP_HMAC_SECRET=change-me-third-long-random

# Gmail SMTP (phase 1)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=465
SMTP_SECURE=true
SMTP_USER=thriio.noreply@gmail.com
SMTP_PASS=abcdefghijklmnop
MAIL_FROM="Thriio <thriio.noreply@gmail.com>"

# Development only: every code is 123456. NEVER set in production.
OTP_DEV_CODE=123456

# Google: the WEB client ID (also the app's serverClientId) + the iOS client ID
GOOGLE_CLIENT_IDS=xxxx-web.apps.googleusercontent.com,xxxx-ios.apps.googleusercontent.com

# Apple: iOS bundle ID (+ Services ID if you add Apple on Android/web later)
APPLE_AUDIENCES=com.thriio.thriio
```

Add `.env` to `.gitignore`.

### C3. `docker-compose.yml` (local PostgreSQL + Redis)

```yaml
services:
  postgres:
    image: postgres:16
    environment:
      POSTGRES_USER: thriio
      POSTGRES_PASSWORD: thriio
      POSTGRES_DB: thriio
    ports: ["5432:5432"]
    volumes: [pgdata:/var/lib/postgresql/data]
  redis:
    image: redis:7
    ports: ["6379:6379"]
volumes:
  pgdata:
```

Start them with `docker compose up -d`.

### C4. `prisma/schema.prisma`

```prisma
generator client {
  provider = "prisma-client-js"
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

enum Role {
  CUSTOMER
  WORKSHOP
  SELLER
}

enum AuthProvider {
  GOOGLE
  APPLE
}

model User {
  id         String         @id @default(uuid())
  /// Always stored lower-case: one email = one account across all roles.
  email      String         @unique
  fullName   String
  phone      String?
  role       Role
  createdAt  DateTime       @default(now())
  identities AuthIdentity[]
  workshop   WorkshopProfile?
  sessions   RefreshToken[]
}

model AuthIdentity {
  id       String       @id @default(uuid())
  provider AuthProvider
  subject  String       // Google "sub" / Apple "sub"
  userId   String
  user     User         @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@unique([provider, subject])
}

model WorkshopProfile {
  userId          String  @id
  user            User    @relation(fields: [userId], references: [id], onDelete: Cascade)
  workshopName    String
  companyNumber   String  // SIRET in France
  vatNumber       String?
  country         String  // ISO code, e.g. FR
  billingAddress  Json
  deliveryAddress Json
  acceptedTermsAt DateTime
}

model RefreshToken {
  id        String    @id @default(uuid())
  userId    String
  user      User      @relation(fields: [userId], references: [id], onDelete: Cascade)
  tokenHash String    @unique
  expiresAt DateTime
  revokedAt DateTime?
}
```

Then run `npx prisma migrate dev --name init`.

### C5. Code generation and checking (Redis) – `src/auth/otp.service.ts`

```ts
import { HttpException, HttpStatus, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { InjectQueue } from '@nestjs/bullmq';
import { Queue } from 'bullmq';
import Redis from 'ioredis';
import { createHmac, randomInt, timingSafeEqual } from 'crypto';

export type OtpPurpose = 'login' | 'registration';

const CODE_TTL_SECONDS = 5 * 60;   // code valid 5 minutes
const RESEND_LOCK_SECONDS = 2 * 60; // matches the app's 02:00 countdown
const MAX_ATTEMPTS = 5;

@Injectable()
export class OtpService {
  private readonly redis: Redis;

  constructor(
    private readonly config: ConfigService,
    @InjectQueue('mail') private readonly mailQueue: Queue,
  ) {
    this.redis = new Redis(config.getOrThrow('REDIS_URL'));
  }

  async request(rawEmail: string, purpose: OtpPurpose, locale = 'fr') {
    const email = rawEmail.trim().toLowerCase();

    // One code per 2 minutes per email and purpose.
    const lock = await this.redis.set(
      `otp:lock:${purpose}:${email}`, '1', 'EX', RESEND_LOCK_SECONDS, 'NX',
    );
    if (lock === null) {
      throw new HttpException({ code: 'TOO_MANY_REQUESTS' }, HttpStatus.TOO_MANY_REQUESTS);
    }

    const devCode = this.config.get<string>('OTP_DEV_CODE');
    const code =
      this.config.get('NODE_ENV') !== 'production' && devCode
        ? devCode
        : randomInt(0, 1_000_000).toString().padStart(6, '0');

    const key = `otp:${purpose}:${email}`;
    await this.redis
      .multi()
      .hset(key, { hash: this.hash(purpose, email, code), attempts: 0 })
      .expire(key, CODE_TTL_SECONDS)
      .exec();

    await this.mailQueue.add(
      'otp',
      { to: email, code, locale },
      { attempts: 3, backoff: { type: 'exponential', delay: 5000 }, removeOnComplete: true },
    );
  }

  /** Throws INVALID_CODE / EXPIRED_CODE / TOO_MANY_ATTEMPTS. Deletes on success. */
  async verify(rawEmail: string, purpose: OtpPurpose, code: string) {
    const email = rawEmail.trim().toLowerCase();
    const key = `otp:${purpose}:${email}`;
    const stored = await this.redis.hgetall(key);

    if (!stored.hash) {
      throw new HttpException({ code: 'EXPIRED_CODE' }, HttpStatus.GONE);
    }
    if (Number(stored.attempts) >= MAX_ATTEMPTS) {
      await this.redis.del(key);
      throw new HttpException({ code: 'TOO_MANY_ATTEMPTS' }, HttpStatus.TOO_MANY_REQUESTS);
    }

    const expected = Buffer.from(stored.hash, 'hex');
    const actual = Buffer.from(this.hash(purpose, email, code), 'hex');

    if (!timingSafeEqual(expected, actual)) {
      await this.redis.hincrby(key, 'attempts', 1);
      throw new HttpException({ code: 'INVALID_CODE' }, HttpStatus.BAD_REQUEST);
    }

    await this.redis.del(key); // single use
    return email;
  }

  private hash(purpose: string, email: string, code: string) {
    return createHmac('sha256', this.config.getOrThrow('OTP_HMAC_SECRET'))
      .update(`${purpose}:${email}:${code}`)
      .digest('hex');
  }
}
```

### C6. Mail worker (BullMQ + Nodemailer) – `src/mail/mail.processor.ts`

```ts
import { Processor, WorkerHost } from '@nestjs/bullmq';
import { ConfigService } from '@nestjs/config';
import { Job } from 'bullmq';
import * as nodemailer from 'nodemailer';

type OtpJob = { to: string; code: string; locale: string };

@Processor('mail')
export class MailProcessor extends WorkerHost {
  private readonly transporter: nodemailer.Transporter;

  constructor(private readonly config: ConfigService) {
    super();
    this.transporter = nodemailer.createTransport({
      host: config.getOrThrow('SMTP_HOST'),
      port: Number(config.getOrThrow('SMTP_PORT')),
      secure: config.get('SMTP_SECURE') === 'true',
      auth: {
        user: config.getOrThrow('SMTP_USER'),
        pass: config.getOrThrow('SMTP_PASS'),
      },
    });
  }

  async process(job: Job<OtpJob>) {
    const { to, code, locale } = job.data;
    const fr = locale.startsWith('fr');

    await this.transporter.sendMail({
      from: this.config.getOrThrow('MAIL_FROM'),
      to,
      subject: fr
        ? `${code} est votre code de vérification Thriio`
        : `${code} is your Thriio verification code`,
      text: fr
        ? `Votre code : ${code}\nIl est valable 5 minutes.\nSi vous n'êtes pas à l'origine de cette demande, ignorez cet e-mail.`
        : `Your code: ${code}\nIt is valid for 5 minutes.\nIf you didn't ask for it, ignore this email.`,
      html: `
        <div style="font-family:Arial,sans-serif;max-width:480px;margin:auto">
          <h2 style="color:#0B1F4D">Thriio</h2>
          <p>${fr ? 'Votre code de vérification :' : 'Your verification code:'}</p>
          <p style="font-size:32px;font-weight:700;letter-spacing:8px;color:#0B1F4D">${code}</p>
          <p style="color:#6B7280">${fr ? 'Valable 5 minutes.' : 'Valid for 5 minutes.'}</p>
        </div>`,
    });
  }
}
```

### C7. Sessions – `src/auth/token.service.ts`

```ts
import { Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import { createHash, randomBytes } from 'crypto';
import { PrismaService } from '../prisma.service';

@Injectable()
export class TokenService {
  constructor(
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
    private readonly prisma: PrismaService,
  ) {}

  async issueSession(user: { id: string; role: string }) {
    const accessToken = await this.jwt.signAsync(
      { sub: user.id, role: user.role },
      { secret: this.config.getOrThrow('JWT_ACCESS_SECRET'), expiresIn: '15m' },
    );

    const refreshToken = randomBytes(48).toString('base64url');
    await this.prisma.refreshToken.create({
      data: {
        userId: user.id,
        tokenHash: createHash('sha256').update(refreshToken).digest('hex'),
        expiresAt: new Date(Date.now() + 30 * 24 * 3600 * 1000),
      },
    });

    return { accessToken, refreshToken };
  }

  /** Short-lived proof that [email] was verified, for the registration steps. */
  onboardingToken(email: string) {
    return this.jwt.signAsync(
      { sub: email, typ: 'onboarding' },
      { secret: this.config.getOrThrow('JWT_ONBOARDING_SECRET'), expiresIn: '30m' },
    );
  }

  async readOnboardingToken(token: string): Promise<string> {
    const payload = await this.jwt.verifyAsync(token, {
      secret: this.config.getOrThrow('JWT_ONBOARDING_SECRET'),
    });
    if (payload.typ !== 'onboarding') throw new Error('wrong token type');
    return payload.sub as string;
  }
}
```

Also add `POST /auth/refresh`, which rotates the refresh token, and
`POST /auth/logout`, which revokes it.

### C8. Google / Apple token checks – `src/auth/social.service.ts`

```ts
import { Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { OAuth2Client } from 'google-auth-library';
import { createRemoteJWKSet, jwtVerify } from 'jose';
import { createHash } from 'crypto';

export type SocialIdentity = {
  provider: 'GOOGLE' | 'APPLE';
  subject: string;
  email: string;
  fullName?: string;
};

const appleKeys = createRemoteJWKSet(new URL('https://appleid.apple.com/auth/keys'));

@Injectable()
export class SocialService {
  private readonly google = new OAuth2Client();

  constructor(private readonly config: ConfigService) {}

  async verifyGoogle(idToken: string): Promise<SocialIdentity> {
    const ticket = await this.google.verifyIdToken({
      idToken,
      audience: this.config.getOrThrow<string>('GOOGLE_CLIENT_IDS').split(','),
    });
    const p = ticket.getPayload();
    if (!p?.email || !p.email_verified) throw new UnauthorizedException({ code: 'EMAIL_NOT_VERIFIED' });

    return { provider: 'GOOGLE', subject: p.sub, email: p.email.toLowerCase(), fullName: p.name };
  }

  async verifyApple(identityToken: string, rawNonce: string, fullName?: string): Promise<SocialIdentity> {
    const { payload } = await jwtVerify(identityToken, appleKeys, {
      issuer: 'https://appleid.apple.com',
      audience: this.config.getOrThrow<string>('APPLE_AUDIENCES').split(','),
    });

    // The app sent sha256(rawNonce) to Apple; it must come back in the token.
    const expectedNonce = createHash('sha256').update(rawNonce).digest('hex');
    if (payload.nonce !== expectedNonce) throw new UnauthorizedException({ code: 'BAD_NONCE' });

    const email = (payload.email as string | undefined)?.toLowerCase();
    const verified = payload.email_verified === true || payload.email_verified === 'true';
    if (!email || !verified) throw new UnauthorizedException({ code: 'EMAIL_NOT_VERIFIED' });

    // Apple sends the name only on the FIRST sign-in, so the app passes it along.
    return { provider: 'APPLE', subject: payload.sub!, email, fullName };
  }
}
```

### C9. Endpoints – `src/auth/auth.controller.ts` (summary)

```ts
@Controller('auth')
export class AuthController {
  constructor(
    private readonly otp: OtpService,
    private readonly tokens: TokenService,
    private readonly social: SocialService,
    private readonly users: UsersService,
  ) {}

  @Post('otp/request') @HttpCode(204)
  request(@Body() b: { email: string; purpose: OtpPurpose; locale?: string }) {
    return this.otp.request(b.email, b.purpose, b.locale);
  }

  @Post('otp/verify') // login
  async verify(@Body() b: { email: string; code: string }) {
    const email = await this.otp.verify(b.email, 'login', b.code);
    const user = await this.users.findByEmail(email);
    if (!user) throw new NotFoundException({ code: 'ACCOUNT_NOT_FOUND' });
    return { ...(await this.tokens.issueSession(user)), user };
  }

  @Post('register/otp/verify')
  async verifyRegistration(@Body() b: { email: string; code: string }) {
    const email = await this.otp.verify(b.email, 'registration', b.code);
    const user = await this.users.findByEmail(email);
    if (user) return { status: 'accountExists', ...(await this.tokens.issueSession(user)) };
    return { status: 'available', onboardingToken: await this.tokens.onboardingToken(email) };
  }

  @Post('google')
  async google(@Body() b: { idToken: string }) {
    return this.loginWith(await this.social.verifyGoogle(b.idToken));
  }

  @Post('apple')
  async apple(@Body() b: { identityToken: string; rawNonce: string }) {
    return this.loginWith(await this.social.verifyApple(b.identityToken, b.rawNonce));
  }

  @Post('register/social')
  async registerSocial(@Body() b: { provider: 'google' | 'apple'; idToken: string; rawNonce?: string; fullName?: string }) {
    const id = b.provider === 'google'
      ? await this.social.verifyGoogle(b.idToken)
      : await this.social.verifyApple(b.idToken, b.rawNonce ?? '', b.fullName);
    if (await this.users.findByEmail(id.email)) throw new ConflictException({ code: 'EMAIL_ALREADY_USED' });
    return {
      status: 'available',
      email: id.email,
      fullName: id.fullName ?? '',
      onboardingToken: await this.tokens.onboardingToken(id.email),
    };
  }

  @Post('register/workshop')
  async registerWorkshop(@Body() dto: RegisterWorkshopDto) {
    const email = await this.tokens.readOnboardingToken(dto.verificationToken);
    if (email !== dto.email.trim().toLowerCase()) throw new UnauthorizedException();
    // Prisma transaction: User(role WORKSHOP) + WorkshopProfile.
    // A unique-email violation (P2002) -> 409 { code: 'EMAIL_ALREADY_USED' }.
    const user = await this.users.createWorkshop(email, dto);
    return { ...(await this.tokens.issueSession(user)), user };
  }

  private async loginWith(id: SocialIdentity) {
    const user = await this.users.findBySocialOrEmail(id); // links the identity on first use
    if (!user) throw new NotFoundException({ code: 'ACCOUNT_NOT_FOUND' });
    return { ...(await this.tokens.issueSession(user)), user };
  }
}
```

**Module wiring in `AppModule`:**
- `ConfigModule.forRoot({ isGlobal: true })`
- `JwtModule.register({})`
- `BullModule.forRoot({ connection: { url: process.env.REDIS_URL } })` and `BullModule.registerQueue({ name: 'mail' })`
- `ThrottlerModule.forRoot([{ ttl: 60_000, limit: 10 }])`
- Providers: `OtpService`, `TokenService`, `SocialService`, `MailProcessor` and `PrismaService`
- Turn on the `ValidationPipe` globally, and use DTOs with `class-validator` (`@IsEmail()`, `@Length(6, 6)`, and so on).

### Error codes the app understands

| HTTP | `code` | App `AuthFailureReason` |
|---|---|---|
| 400 | `INVALID_CODE` | `invalidCode` |
| 410 | `EXPIRED_CODE` | `expiredCode` |
| 429 | `TOO_MANY_ATTEMPTS` / `TOO_MANY_REQUESTS` | `tooManyAttempts` |
| 409 | `EMAIL_ALREADY_USED` | `emailAlreadyUsed` |
| 404 | `ACCOUNT_NOT_FOUND` | *(new)* `accountNotFound` |
| none / 5xx | – | `network` |

---

## Part D – Google & Apple console configuration

The app ID is **`com.thriio.thriio`** on both Android and iOS.

### D1. Google Cloud Console (https://console.cloud.google.com)

1. Create the project **Thriio**. Under **APIs & Services → OAuth consent screen**, choose External, enter the app name, support email and logo, and add the scopes `email`, `profile` and `openid`.
2. Under **Credentials → Create OAuth client ID**, create three client IDs:
   - **Web application.** This is the `serverClientId`; the backend checks tokens against it.
   - **Android:** package `com.thriio.thriio` plus the **SHA-1** of each signing key. Run `cd android && ./gradlew signingReport` and add both the debug and the release SHA-1. If you publish through Google Play, also add the Play App Signing SHA-1.
   - **iOS:** bundle ID `com.thriio.thriio`.
3. Put the Web and iOS client IDs in `GOOGLE_CLIENT_IDS` on the backend.

### D2. Apple Developer (https://developer.apple.com)

This needs a paid Apple Developer account.

1. Go to **Certificates, IDs & Profiles → Identifiers → App ID `com.thriio.thriio`** and turn on **Sign in with Apple**.
2. In Xcode, open `ios/Runner.xcworkspace`, select the Runner target, go to **Signing & Capabilities**, click **+ Capability** and add **Sign in with Apple**.
3. Users can hide their email, which gives a `@privaterelay.appleid.com` address. To email codes to those addresses, go to **Services → Sign in with Apple for Email Communication** and register the Gmail sender address. Later, register the client's domain the same way.
4. App Store rule 4.8: an iOS app that offers Google sign-in must also offer Sign in with Apple, which we already do.
5. **Android + Apple** needs a Services ID plus a web redirect through the backend. **Suggestion:** show the Apple button on iOS only in phase 1 and add Android later.

---

## Part E – Flutter app step by step

### E1. Packages

```bash
flutter pub add google_sign_in sign_in_with_apple crypto
```

`dio` and `flutter_secure_storage` are already in `pubspec.yaml`.

### E2. Build-time configuration

Pass the settings at build time; nothing secret goes in the app:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:3000 \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=xxxx-web.apps.googleusercontent.com \
  --dart-define=GOOGLE_IOS_CLIENT_ID=xxxx-ios.apps.googleusercontent.com
```

Which `API_BASE_URL` to use:
- **Android emulator:** `http://10.0.2.2:3000`
- **iOS simulator:** `http://localhost:3000`
- **Physical phone:** `http://<your PC's LAN IP>:3000`
- **Production:** `https://api.<domain>`

Plain `http` on Android works only in debug builds. Add `android:usesCleartextTraffic="true"` to `android/app/src/debug/AndroidManifest.xml`.

**iOS `ios/Runner/Info.plist`** (Google):

```xml
<key>GIDClientID</key>
<string>xxxx-ios.apps.googleusercontent.com</string>
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <!-- the iOS client ID reversed -->
      <string>com.googleusercontent.apps.xxxx-ios</string>
    </array>
  </dict>
</array>
```

### E3. `lib/core/config/app_config.dart`

```dart
class AppConfig {
  AppConfig._();

  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const googleServerClientId =
      String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
  static const googleIosClientId =
      String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');

  /// No API configured -> the app keeps using FakeAuthRepository.
  static bool get hasApi => apiBaseUrl.isNotEmpty;
}
```

### E4. `lib/core/storage/token_storage.dart`

```dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  Future<void> save({required String access, required String refresh}) async {
    await _storage.write(key: 'access_token', value: access);
    await _storage.write(key: 'refresh_token', value: refresh);
  }

  Future<String?> get accessToken => _storage.read(key: 'access_token');
  Future<String?> get refreshToken => _storage.read(key: 'refresh_token');

  Future<void> clear() => _storage.deleteAll();
}
```

### E5. `lib/features/common/auth/data/services/social_auth_service.dart`

```dart
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../../core/config/app_config.dart';

class GoogleResult {
  const GoogleResult(this.idToken, this.email, this.fullName);
  final String idToken;
  final String email;
  final String fullName;
}

class AppleResult {
  const AppleResult(this.identityToken, this.rawNonce, this.fullName);
  final String identityToken;
  final String rawNonce;
  final String? fullName;
}

/// Opens the native Google / Apple sheets and returns their tokens.
class SocialAuthService {
  bool _googleReady = false;

  Future<GoogleResult> google() async {
    final signIn = GoogleSignIn.instance;

    if (!_googleReady) {
      await signIn.initialize(
        clientId: AppConfig.googleIosClientId.isEmpty
            ? null
            : AppConfig.googleIosClientId, // used on iOS only
        serverClientId: AppConfig.googleServerClientId,
      );
      _googleReady = true;
    }

    final account = await signIn.authenticate(); // throws if cancelled
    final idToken = account.authentication.idToken;
    if (idToken == null) throw StateError('No Google ID token');

    return GoogleResult(idToken, account.email, account.displayName ?? '');
  }

  Future<AppleResult> apple() async {
    final rawNonce = _nonce();

    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
    );

    final token = credential.identityToken;
    if (token == null) throw StateError('No Apple identity token');

    final name = [credential.givenName, credential.familyName]
        .whereType<String>()
        .join(' ')
        .trim();

    return AppleResult(token, rawNonce, name.isEmpty ? null : name);
  }

  String _nonce([int length = 32]) {
    const chars =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }
}
```

The `google_sign_in` API above is version 7. Check the package's README if
a newer major version changes it.

### E6. `lib/features/common/auth/data/repositories/http_auth_repository.dart`

```dart
import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../../core/storage/token_storage.dart';
import '../../domain/entities/workshop_registration.dart';
import '../../domain/repositories/auth_repository.dart';
import '../services/social_auth_service.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._dio, this._tokens, this._social);

  final Dio _dio;
  final TokenStorage _tokens;
  final SocialAuthService _social;

  @override
  Future<void> requestEmailCode(
    String email, {
    EmailCodePurpose purpose = EmailCodePurpose.login,
  }) => _call(() => _dio.post('/auth/otp/request', data: {
        'email': email,
        'purpose': purpose.name, // "login" | "registration"
      }));

  @override
  Future<void> verifyEmailCode({required String email, required String code}) async {
    final res = await _call(
      () => _dio.post('/auth/otp/verify', data: {'email': email, 'code': code}),
    );
    await _saveSession(res.data);
  }

  @override
  Future<RegistrationEmailCheck> verifyRegistrationCode({
    required String email,
    required String code,
  }) async {
    final res = await _call(() => _dio.post(
          '/auth/register/otp/verify',
          data: {'email': email, 'code': code},
        ));
    final data = res.data as Map<String, dynamic>;

    if (data['status'] == 'accountExists') {
      await _saveSession(data); // "Log In" in the dialog just closes the screen
      return const RegistrationEmailCheck(status: RegistrationEmailStatus.accountExists);
    }

    return RegistrationEmailCheck(
      status: RegistrationEmailStatus.available,
      onboardingToken: data['onboardingToken'] as String,
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    final g = await _socialCall(_social.google);
    final res = await _call(() => _dio.post('/auth/google', data: {'idToken': g.idToken}));
    await _saveSession(res.data);
  }

  @override
  Future<void> signInWithApple() async {
    final a = await _socialCall(_social.apple);
    final res = await _call(() => _dio.post('/auth/apple', data: {
          'identityToken': a.identityToken,
          'rawNonce': a.rawNonce,
        }));
    await _saveSession(res.data);
  }

  /// Registration: the server checks the token and returns an onboarding
  /// token, which the screen uses as the verification token.
  @override
  Future<SocialProfile> fetchGoogleProfile() async {
    final g = await _socialCall(_social.google);
    return _registerSocial({'provider': 'google', 'idToken': g.idToken});
  }

  @override
  Future<SocialProfile> fetchAppleProfile() async {
    final a = await _socialCall(_social.apple);
    return _registerSocial({
      'provider': 'apple',
      'idToken': a.identityToken,
      'rawNonce': a.rawNonce,
      'fullName': a.fullName,
    });
  }

  @override
  Future<void> registerWorkshop(WorkshopRegistration d) async {
    Map<String, dynamic> address(PostalAddress a) => {
          'line1': a.line1,
          'line2': a.line2,
          'postalCode': a.postalCode,
          'city': a.city,
          'country': a.country.isoCode,
        };

    final res = await _call(() => _dio.post('/auth/register/workshop', data: {
          'workshopName': d.workshopName,
          'companyNumber': d.companyNumber,
          'vatNumber': d.vatNumber,
          'fullName': d.fullName,
          'email': d.email,
          'phone': d.phone,
          'billingAddress': address(d.billingAddress),
          'deliveryAddress': address(d.deliveryAddress),
          'acceptedTerms': d.acceptedTerms,
          'verificationToken': d.verificationToken,
        }));
    await _saveSession(res.data);
  }

  // ---------- helpers ----------

  Future<SocialProfile> _registerSocial(Map<String, dynamic> body) async {
    final res = await _call(() => _dio.post('/auth/register/social', data: body));
    final data = res.data as Map<String, dynamic>;
    return SocialProfile(
      fullName: data['fullName'] as String? ?? '',
      email: data['email'] as String,
      idToken: data['onboardingToken'] as String,
    );
  }

  Future<void> _saveSession(dynamic data) => _tokens.save(
        access: data['accessToken'] as String,
        refresh: data['refreshToken'] as String,
      );

  /// Cancelling the native sheet is not an error worth a message.
  Future<T> _socialCall<T>(Future<T> Function() open) async {
    try {
      return await open();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) rethrow;
      throw const AuthFailure(AuthFailureReason.network);
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) rethrow;
      throw const AuthFailure(AuthFailureReason.network);
    }
  }

  /// Turns API error codes into [AuthFailure]s the screens already show.
  Future<Response<dynamic>> _call(Future<Response<dynamic>> Function() send) async {
    try {
      return await send();
    } on DioException catch (e) {
      final data = e.response?.data;
      final code = data is Map ? data['code'] : null;
      throw AuthFailure(switch (code) {
        'INVALID_CODE' => AuthFailureReason.invalidCode,
        'EXPIRED_CODE' => AuthFailureReason.expiredCode,
        'TOO_MANY_ATTEMPTS' || 'TOO_MANY_REQUESTS' => AuthFailureReason.tooManyAttempts,
        'EMAIL_ALREADY_USED' => AuthFailureReason.emailAlreadyUsed,
        _ => AuthFailureReason.network,
      });
    }
  }
}
```

The screens need to ignore a cancelled sheet. In `_run` / `_signInWith`,
catch `GoogleSignInException` and `SignInWithAppleAuthorizationException`
and return without showing a message.

### E7. Switch the provider – `auth_repository_provider.dart`

```dart
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (!AppConfig.hasApi) return FakeAuthRepository(); // tests / offline demo

  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json'},
  ));

  return HttpAuthRepository(dio, TokenStorage(), SocialAuthService());
});
```

Tests keep overriding this provider with `FakeAuthRepository`, so they
don't change.

### E8. Small app additions still needed

1. **`ACCOUNT_NOT_FOUND` on login.** Add `AuthFailureReason.accountNotFound` with a message that offers **Create Account**. Alternatively, the server could create a customer account automatically on first login; that's a product decision.
2. **Locale for the email.** Send the app's language (`fr` / `en`) with `otp/request`, so the code email matches it.
3. **Signed-in state.** Add a session provider that reads `TokenStorage`, so the profile popup shows the account and a **Log out** option.
4. **Refresh tokens.** Add a Dio interceptor that adds `Authorization: Bearer <access>` to requests. On a `401`, it calls `/auth/refresh` once, then retries the request.

---

## Part F – Test checklist

1. Run `docker compose up -d`, then `npx prisma migrate dev`, then `npm run start:dev`.
2. To test real emails, remove `OTP_DEV_CODE` from `.env`.
3. Run the app with `--dart-define=API_BASE_URL=...`, request a code, and check that the email arrives in the Gmail recipient's inbox (and look in Spam).
4. Try the error cases:
   - a wrong code, five times in a row
   - waiting more than 5 minutes for an expired code
   - resending before 02:00
   - registering with an email that already has an account
5. Google sign-in on an Android **debug** build only works once the debug SHA-1 is added. A release build needs the release (or Play) SHA-1.
6. Apple sign-in only works on a real iPhone or a simulator signed in to an Apple ID, with the capability added.

## Production checklist (before launch)

- `OTP_DEV_CODE` is **not set**, and `NODE_ENV=production`.
- Gmail is replaced by the client's provider, with the domain's SPF, DKIM and DMARC set up.
- The API runs only on HTTPS, and the secrets are kept in the hosting provider's secret manager.
- PostgreSQL, Redis and S3 are hosted in the EU (GDPR).
