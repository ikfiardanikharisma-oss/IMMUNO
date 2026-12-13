import { Router } from 'express';
import { z } from 'zod';
import {
  handleChangePassword,
  handleForgotPassword,
  handleGetMe,
  handleLogin,
  handleRegister,
  handleResetPassword,
} from '../controllers/auth.controller';
import { APP_CONFIG } from '../lib/config';
import { requireAuth } from '../middlewares/auth.middleware';
import { authRateLimiter } from '../middlewares/rateLimit.middleware';
import { validate } from '../middlewares/validate.middleware';

const registerBodySchema = z.object({
  username: z
    .string({ error: 'Username samaran wajib diisi.' })
    .trim()
    .toLowerCase()
    .regex(
      APP_CONFIG.USERNAME_REGEX,
      'Username harus 3–20 karakter (huruf kecil, angka, atau garis bawah).',
    ),
  email: z
    .string({ error: 'Email wajib diisi.' })
    .trim()
    .toLowerCase()
    .email('Format email tidak valid.'),
  password: z
    .string({ error: 'Kata sandi wajib diisi.' })
    .min(
      APP_CONFIG.PASSWORD_MIN_LENGTH,
      `Kata sandi minimal ${APP_CONFIG.PASSWORD_MIN_LENGTH} karakter.`,
    ),
  conditions: z.array(z.string().trim()).optional(),
  city: z.string().trim().max(100, 'Nama kota maksimal 100 karakter.').optional(),
});

const loginBodySchema = z.object({
  identifier: z
    .string({ error: 'Email atau username wajib diisi.' })
    .trim()
    .min(1, 'Email atau username wajib diisi.'),
  password: z
    .string({ error: 'Kata sandi wajib diisi.' })
    .min(1, 'Kata sandi wajib diisi.'),
});

const forgotPasswordBodySchema = z.object({
  email: z
    .string({ error: 'Email wajib diisi.' })
    .trim()
    .toLowerCase()
    .email('Format email tidak valid.'),
});

const resetPasswordBodySchema = z.object({
  token: z
    .string({ error: 'Token reset wajib diisi.' })
    .trim()
    .min(1, 'Token reset tidak valid.'),
  password: z
    .string({ error: 'Kata sandi baru wajib diisi.' })
    .min(
      APP_CONFIG.PASSWORD_MIN_LENGTH,
      `Kata sandi minimal ${APP_CONFIG.PASSWORD_MIN_LENGTH} karakter.`,
    ),
});

const changePasswordBodySchema = z.object({
  currentPassword: z
    .string({ error: 'Kata sandi saat ini wajib diisi.' })
    .min(1, 'Kata sandi saat ini wajib diisi.'),
  newPassword: z
    .string({ error: 'Kata sandi baru wajib diisi.' })
    .min(
      APP_CONFIG.PASSWORD_MIN_LENGTH,
      `Kata sandi baru minimal ${APP_CONFIG.PASSWORD_MIN_LENGTH} karakter.`,
    ),
});

export const authRouter = Router();

authRouter.post(
  '/register',
  validate({ body: registerBodySchema }),
  handleRegister,
);
authRouter.post(
  '/login',
  authRateLimiter,
  validate({ body: loginBodySchema }),
  handleLogin,
);
authRouter.get('/me', requireAuth, handleGetMe);
authRouter.post(
  '/forgot-password',
  authRateLimiter,
  validate({ body: forgotPasswordBodySchema }),
  handleForgotPassword,
);
authRouter.post(
  '/reset-password',
  validate({ body: resetPasswordBodySchema }),
  handleResetPassword,
);
authRouter.patch(
  '/password',
  requireAuth,
  validate({ body: changePasswordBodySchema }),
  handleChangePassword,
);
