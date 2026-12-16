# Thriio API

This is the backend for the Thriio mobile app. It runs on NestJS 12 and uses:
- PostgreSQL through Prisma 7
- Redis
- BullMQ to queue emails
- Gmail SMTP to send them

Login has no passwords. Users sign in with a 6-digit email code or with Google.

## Structure

```
Thriio-Backend/
├── docker-compose.yml          # local PostgreSQL 16 + Redis 7
├── prisma.config.ts            # Prisma 7 config (DATABASE_URL)
├── prisma/
│   ├── schema.prisma           # User, AuthIdentity, WorkshopProfile, RefreshToken
│   └── migrations/             # SQL migrations
├── .env.example                # copy to .env
└── src/
    ├── main.ts                 # validation pipe, { code, message } errors, port
    ├── app.module.ts           # config, rate limits, BullMQ, modules
    ├── common/                 # error codes + exception filter
    ├── prisma/                 # PrismaService (pg adapter)
    ├── redis/                  # shared Redis client
    ├── mail/
    │   ├── mail.service.ts     # puts emails on the "mail" queue
    │   ├── mail.processor.ts   # BullMQ worker: sends over SMTP (Gmail)
    │   └── templates/          # FR / EN verification-code email
    ├── auth/
    │   ├── auth.controller.ts  # /auth/* endpoints
    │   ├── auth.service.ts     # login / registration flows
    │   ├── otp.service.ts      # 6-digit codes in Redis
    │   ├── token.service.ts    # access JWT, refresh tokens, onboarding token
    │   ├── google.service.ts   # checks Google ID tokens
    │   ├── jwt-auth.guard.ts   # Bearer access token
    │   └── dto/                # request validation
    ├── users/                  # GET /users/me
    └── health/                 # GET /health
```

Features still to come each get their own folder under `src/`: `catalog/`, `orders/`, `requests/`, `sellers/` (documents and face verification) and `storage/` (S3).

## Run it locally

1. Install the packages:
   ```bash
   npm install
   ```
2. Create your settings file:
   ```bash
   cp .env.example .env
   ```
   Then fill in `.env`; see below.
3. Start PostgreSQL and Redis. Docker Desktop must be running first:
   ```bash
   docker compose up -d
   ```
4. Generate the database client and create the tables:
   ```bash
   npm run db:generate
   npm run db:migrate
   ```
5. Start the API on http://localhost:3000:
   ```bash
   npm run start:dev
   ```
   At start-up, the log shows `SMTP connection OK` when the Gmail settings work.

### `.env`

| Key | Value |
|---|---|
| `JWT_ACCESS_SECRET`, `JWT_ONBOARDING_SECRET`, `OTP_HMAC_SECRET` | Three **different** long random strings. Make each one with `node -e "console.log(require('crypto').randomBytes(48).toString('base64url'))"` |
| `SMTP_USER` | The Gmail address |
| `SMTP_PASS` | The 16-character **app password**, without spaces |
| `MAIL_FROM` | `"Thriio <same Gmail address>"` |
| `OTP_DEV_CODE` | Leave **empty** to send real codes. If you set `123456`, every code is `123456` (development only; ignored when `NODE_ENV=production`). |
| `GOOGLE_CLIENT_IDS` | The Web client ID and the iOS client ID, separated by a comma (see "Google sign-in") |

Never commit `.env`; it is listed in `.gitignore`.

## Endpoints

Every error body is `{ "code": "...", "message": "..." }`.

| Method & path | Body | Answer |
|---|---|---|
| `POST /auth/otp/request` | `{ email, purpose: "login" \| "registration", locale: "fr" \| "en" }` | `204`. The answer is the same whether or not the account exists. |
| `POST /auth/otp/verify` | `{ email, code }` | A session, or `404 ACCOUNT_NOT_FOUND` |
| `POST /auth/register/otp/verify` | `{ email, code }` | `{ status: "available", onboardingToken }`, or `{ status: "accountExists", ...session }` |
| `POST /auth/google` | `{ idToken }` | A session, or `404 ACCOUNT_NOT_FOUND` |
| `POST /auth/register/social` | `{ provider: "google", idToken }` | `{ status, email, fullName, onboardingToken }`, or `409 EMAIL_ALREADY_USED` |
| `POST /auth/register/workshop` | The workshop form plus `verificationToken` (the onboarding token) | `201` and a session |
| `POST /auth/refresh` | `{ refreshToken }` | A new session. The old refresh token stops working. |
| `POST /auth/logout` | `{ refreshToken }` | `204` |
| `GET /users/me` | Header `Authorization: Bearer <accessToken>` | The signed-in user |
| `GET /health` | – | `{ status: "ok" }` |

A session looks like this: `{ accessToken, refreshToken, expiresIn, user: { id, email, fullName, role } }`.

### Code rules

- A code is 6 digits and is valid for **5 minutes**.
- The user can ask for a new code only after **2 minutes**, which matches the app's 02:00 countdown.
- After **5** wrong tries, the user needs a new code.
- A code works only once.
- Only a hash of the code is stored, in Redis. It is never logged.
- Each IP address is also rate-limited.

| Error code | HTTP |
|---|---|
| `INVALID_CODE` | 400 |
| `EXPIRED_CODE` | 410 |
| `TOO_MANY_ATTEMPTS`, `TOO_MANY_REQUESTS` | 429 |
| `EMAIL_ALREADY_USED` | 409 |
| `ACCOUNT_NOT_FOUND` | 404 |
| `INVALID_TOKEN` | 401 |
| `PROVIDER_NOT_CONFIGURED` | 503 |
| `VALIDATION_FAILED` | 400 |

## Gmail SMTP (phase 1)

1. Use the dedicated Gmail account, with 2-Step Verification turned on.
2. Create a password at https://myaccount.google.com/apppasswords and put it in `SMTP_PASS`.

Gmail sends at most about 500 emails a day, and its emails land in spam more often. To move to the client's email provider later, change `SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE`, `SMTP_USER`, `SMTP_PASS` and `MAIL_FROM`. No code changes.

## Google sign-in

In Google Cloud Console, go to **APIs & Services → Credentials** and create these **OAuth client IDs**:

1. **Web application.** Put its ID in `GOOGLE_CLIENT_IDS` here, and pass it to the app as `GOOGLE_SERVER_CLIENT_ID`.
2. **Android**, with package `com.thriio.thriio` and the SHA-1 of the signing key. To get the SHA-1, run `cd android && ./gradlew signingReport` in the app folder. Add the debug SHA-1 now and the release SHA-1 later.
3. **iOS**, with bundle ID `com.thriio.thriio`. Put its ID in `GOOGLE_CLIENT_IDS` too, and pass it to the app as `GOOGLE_IOS_CLIENT_ID`.

The API accepts a Google ID token only when:
- its audience is one of `GOOGLE_CLIENT_IDS`
- Google's signature is valid
- the token has not expired
- the email is verified

## Tests

```bash
npm test           # unit tests (codes, email template)
npm run test:e2e   # needs docker compose up -d and a filled .env
```
