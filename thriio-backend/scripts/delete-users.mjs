// Deletes Thriio accounts completely, for development and support.
//
//   node scripts/delete-users.mjs a@example.com b@example.com         (preview)
//   node scripts/delete-users.mjs a@example.com b@example.com --yes   (delete)
//
// For each email it removes:
//   - login: sessions (refresh tokens), Google / Apple links, pending email
//     codes in Redis
//   - registration: the user, workshop profile, saved addresses
//   - seller application: the profile awaiting admin review and its
//     documents, including the uploaded files in storage
//   - orders, and the profile photo / workshop logo files
//
// Reads DATABASE_URL, REDIS_URL and S3_* from .env (same defaults as the API).
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
require('dotenv').config({ quiet: true });
const { Client } = require('pg');
const Redis = require('ioredis');
const { S3Client, DeleteObjectCommand } = require('@aws-sdk/client-s3');

const args = process.argv.slice(2);
const confirmed = args.includes('--yes');
const emails = [
  ...new Set(
    args.filter((a) => !a.startsWith('--')).map((e) => e.trim().toLowerCase()),
  ),
];

if (emails.length === 0) {
  console.error('Usage: node scripts/delete-users.mjs <email> [...] [--yes]');
  process.exit(1);
}
if (process.env.NODE_ENV === 'production' && !args.includes('--production')) {
  console.error('Refusing to run with NODE_ENV=production (add --production).');
  process.exit(1);
}

const env = (name, fallback) => process.env[name] || fallback;
const db = new Client({ connectionString: env('DATABASE_URL') });
await db.connect();

try {
  const { rows: users } = await db.query(
    `SELECT u.id, u.email, u.role, u."avatarKey",
            w."workshopName", w."logoKey",
            s.status AS "sellerStatus", s."businessName"
       FROM "User" u
       LEFT JOIN "WorkshopProfile" w ON w."userId" = u.id
       LEFT JOIN "SellerProfile" s ON s."userId" = u.id
      WHERE u.email = ANY($1)`,
    [emails],
  );

  const missing = emails.filter((e) => !users.some((u) => u.email === e));
  for (const email of missing) console.log(`- ${email}: no account, skipped`);
  if (users.length === 0) process.exit(0);

  const ids = users.map((u) => u.id);
  const count = async (sql) =>
    Object.fromEntries(
      (await db.query(sql, [ids])).rows.map((r) => [r.id, Number(r.n)]),
    );
  const sessions = await count(
    `SELECT "userId" id, count(*) n FROM "RefreshToken" WHERE "userId" = ANY($1) GROUP BY 1`,
  );
  const identities = await count(
    `SELECT "userId" id, count(*) n FROM "AuthIdentity" WHERE "userId" = ANY($1) GROUP BY 1`,
  );
  const orders = await count(
    `SELECT "userId" id, count(*) n FROM "Order" WHERE "userId" = ANY($1) GROUP BY 1`,
  );
  const { rows: documents } = await db.query(
    `SELECT "sellerId" id, type, key FROM "SellerDocument" WHERE "sellerId" = ANY($1)`,
    [ids],
  );

  const files = [];
  for (const u of users) {
    const docs = documents.filter((d) => d.id === u.id);
    const own = [u.avatarKey, u.logoKey, ...docs.map((d) => d.key)].filter(
      Boolean,
    );
    files.push(...own);

    console.log(`\n${u.email}  (${u.role})`);
    if (u.workshopName) console.log(`  workshop: ${u.workshopName}`);
    if (u.sellerStatus) {
      console.log(
        `  seller application: ${u.businessName}, ${u.sellerStatus}, ` +
          `${docs.length} document(s)`,
      );
    }
    console.log(
      `  sessions: ${sessions[u.id] ?? 0}, Google/Apple links: ` +
        `${identities[u.id] ?? 0}, orders: ${orders[u.id] ?? 0}, ` +
        `stored files: ${own.length}`,
    );
  }

  if (!confirmed) {
    console.log('\nPreview only. Run again with --yes to delete.');
    process.exit(0);
  }

  // 1. Database, in one transaction. Every table is named so nothing is left
  //    even if a cascade rule changes later.
  await db.query('BEGIN');
  try {
    await db.query(`DELETE FROM "SellerDocument" WHERE "sellerId" = ANY($1)`, [
      ids,
    ]);
    await db.query(`DELETE FROM "SellerProfile" WHERE "userId" = ANY($1)`, [
      ids,
    ]);
    await db.query(
      `DELETE FROM "OrderItem" WHERE "orderId" IN (SELECT id FROM "Order" WHERE "userId" = ANY($1))`,
      [ids],
    );
    await db.query(`DELETE FROM "Order" WHERE "userId" = ANY($1)`, [ids]);
    await db.query(`DELETE FROM "WorkshopProfile" WHERE "userId" = ANY($1)`, [
      ids,
    ]);
    await db.query(`DELETE FROM "RefreshToken" WHERE "userId" = ANY($1)`, [
      ids,
    ]);
    await db.query(`DELETE FROM "AuthIdentity" WHERE "userId" = ANY($1)`, [
      ids,
    ]);
    const { rowCount } = await db.query(
      `DELETE FROM "User" WHERE id = ANY($1)`,
      [ids],
    );
    await db.query('COMMIT');
    console.log(`\nDatabase: ${rowCount} account(s) deleted.`);
  } catch (error) {
    await db.query('ROLLBACK');
    throw error;
  }

  // 2. Uploaded files (seller documents, logo, photo).
  const s3 = new S3Client({
    endpoint: env('S3_ENDPOINT', 'http://localhost:8333'),
    region: env('S3_REGION', 'us-east-1'),
    forcePathStyle: true,
    credentials: {
      accessKeyId: env('S3_ACCESS_KEY_ID', 'thriio'),
      secretAccessKey: env('S3_SECRET_ACCESS_KEY', 'thriio-dev-secret'),
    },
    requestChecksumCalculation: 'WHEN_REQUIRED',
    responseChecksumValidation: 'WHEN_REQUIRED',
  });
  let removed = 0;
  for (const key of files) {
    try {
      await s3.send(
        new DeleteObjectCommand({
          Bucket: env('S3_BUCKET', 'thriio'),
          Key: key,
        }),
      );
      removed++;
    } catch (error) {
      console.warn(`  could not delete file ${key}: ${error.message}`);
    }
  }
  console.log(`Storage: ${removed} of ${files.length} file(s) deleted.`);

  // 3. Pending email codes and resend locks.
  const redis = new Redis(env('REDIS_URL', 'redis://localhost:6379'), {
    lazyConnect: true,
    maxRetriesPerRequest: 1,
  });
  try {
    await redis.connect();
    const keys = emails.flatMap((email) =>
      ['login', 'registration'].flatMap((purpose) => [
        `otp:${purpose}:${email}`,
        `otp:lock:${purpose}:${email}`,
      ]),
    );
    const n = await redis.del(...keys);
    console.log(`Redis: ${n} pending code key(s) deleted.`);
  } catch (error) {
    console.warn(
      `Redis not reachable, codes expire on their own: ${error.message}`,
    );
  } finally {
    redis.disconnect();
  }
} finally {
  await db.end();
}
