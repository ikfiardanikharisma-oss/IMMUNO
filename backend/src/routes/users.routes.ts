import { Router } from 'express';
import { z } from 'zod';
import {
  handleBlockUser,
  handleGetUserProfile,
  handleListUserPosts,
  handleSearchUsers,
  handleUnblockUser,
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

export const usersRouter = Router();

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
