import 'dotenv/config';
import { z } from 'zod';
import { APP_CONFIG } from './config';

const envSchema = z.object({
  NODE_ENV: z
    .enum(['development', 'production', 'test'])
    .default('development'),
  PORT: z.coerce.number().int().positive().default(3000),
  DATABASE_URL: z
    .string()
    .min(1, 'DATABASE_URL wajib diisi di .env')
    .refine(
      (val) => val.startsWith('mysql://') || val.startsWith('mysqls://'),
      'DATABASE_URL harus menggunakan protokol mysql://',
    ),
  JWT_SECRET: z
    .string()
    .min(16, 'JWT_SECRET minimal 16 karakter di .env'),
  JWT_EXPIRES_IN: z.string().min(1).default(APP_CONFIG.JWT_EXPIRES_IN),
  CORS_ORIGIN: z.string().default('*'),
  SMTP_HOST: z.string().optional().default(''),
  SMTP_PORT: z.coerce.number().int().positive().default(587),
  SMTP_USER: z.string().optional().default(''),
  SMTP_PASS: z.string().optional().default(''),
  SMTP_FROM: z.string().default('Immuno <no-reply@immuno.local>'),
});

const parsed = envSchema.safeParse(process.env);

if (!parsed.success) {
  console.error('Konfigurasi environment (.env) tidak valid:');
  for (const issue of parsed.error.issues) {
    console.error(`- ${issue.path.join('.')}: ${issue.message}`);
  }
  process.exit(1);
}

export const env = parsed.data;
