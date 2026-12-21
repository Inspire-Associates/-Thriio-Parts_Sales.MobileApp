import { z } from 'zod';

const schema = z.object({
  VITE_API_URL: z.string().url(),
  VITE_MARKET: z.enum(['prod', 'sandbox']).default('sandbox'),
});

const parsed = schema.safeParse(import.meta.env);
if (!parsed.success) {
  throw new Error('Invalid environment: ' + parsed.error.message);
}

export const env = { apiUrl: parsed.data.VITE_API_URL, market: parsed.data.VITE_MARKET };
