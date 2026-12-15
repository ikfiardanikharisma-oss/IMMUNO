import { Router } from 'express';
import { ConditionType } from '@prisma/client';
import { z } from 'zod';
import {
  handleBlockUser,
  handleGetUserProfile,
  handleListUserPosts,
  handleSearchUsers,
  handleUnblockUser,
  handleUpdateMyProfile,
} from '../controllers/friends.controller';
import { requireAuth } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const idParamsSchema = z.object({
  id: z.string().uuid('ID pengguna tidak valid.'),
});

const searchUsersQuerySchema = z.object({
  q: z
    .string({ error: 'Kata kunci pencarian wajib diisi.' })
    .trim()
    .min(2, 'Kata kunci pencarian minimal 2 karakter.'),
});

const cursorQuerySchema = z.object({
  cursor: z.string().uuid('Cursor paginasi tidak valid.').optional(),
});

const conditionValues = Object.values(ConditionType) as [
  ConditionType,
  ...ConditionType[],
];

const updateMyProfileBodySchema = z
  .object({
    city: z
      .string()
      .trim()
      .max(100, 'Kota maksimal 100 karakter.')
      .optional(),
    conditions: z
      .array(
        z.enum(conditionValues, {
          error: 'Pilihan kondisi tidak valid.',
        }),
      )
      .max(20, 'Maksimal 20 kondisi.')
      .optional(),
  })
  .refine(
    (data) => data.city !== undefined || data.conditions !== undefined,
    { message: 'Minimal satu field (city atau conditions) harus diisi.' },
  );

export const usersRouter = Router();

usersRouter.patch(
  '/me',
  requireAuth,
  validate({ body: updateMyProfileBodySchema }),
  handleUpdateMyProfile,
);

usersRouter.get(
  '/search',
  requireAuth,
  validate({ query: searchUsersQuerySchema }),
  handleSearchUsers,
);

usersRouter.get(
  '/:id',
  requireAuth,
  validate({ params: idParamsSchema }),
  handleGetUserProfile,
);

usersRouter.get(
  '/:id/posts',
  requireAuth,
  validate({ params: idParamsSchema, query: cursorQuerySchema }),
  handleListUserPosts,
);

usersRouter.post(
  '/:id/block',
  requireAuth,
  validate({ params: idParamsSchema }),
  handleBlockUser,
);

usersRouter.delete(
  '/:id/block',
  requireAuth,
  validate({ params: idParamsSchema }),
  handleUnblockUser,
);
