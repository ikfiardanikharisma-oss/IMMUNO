import { Router } from 'express';
import { z } from 'zod';
import {
  handleDeleteBookmark,
  handleListBookmarks,
  handlePutBookmark,
  handleSearchPosts,
} from '../controllers/bookmarks.controller';
import { requireAuth } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const postIdParamsSchema = z.object({
  id: z.string().uuid('ID postingan tidak valid.'),
});

const cursorQuerySchema = z.object({
  cursor: z.string().uuid('Cursor paginasi tidak valid.').optional(),
});

const searchQuerySchema = z.object({
  q: z
    .string({ error: 'Kata kunci pencarian wajib diisi.' })
    .trim()
    .min(2, 'Kata kunci pencarian minimal 2 karakter.'),
  cursor: z.string().uuid('Cursor paginasi tidak valid.').optional(),
});

export const postBookmarksRouter = Router();

postBookmarksRouter.put(
  '/:id/bookmark',
  requireAuth,
  validate({ params: postIdParamsSchema }),
  handlePutBookmark,
);

postBookmarksRouter.delete(
  '/:id/bookmark',
  requireAuth,
  validate({ params: postIdParamsSchema }),
  handleDeleteBookmark,
);

export const bookmarksRouter = Router();

bookmarksRouter.get(
  '/',
  requireAuth,
  validate({ query: cursorQuerySchema }),
  handleListBookmarks,
);

export const searchRouter = Router();

searchRouter.get(
  '/',
  requireAuth,
  validate({ query: searchQuerySchema }),
  handleSearchPosts,
);
