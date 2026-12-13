import { Router } from 'express';
import { CommentKind } from '@prisma/client';
import { z } from 'zod';
import {
  handleCreatePostComment,
  handleDeleteComment,
  handleListPostComments,
} from '../controllers/comments.controller';
import { APP_CONFIG } from '../lib/config';
import { requireAuth } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const idParamsSchema = z.object({
  id: z.string().uuid('ID tidak valid.'),
});

const listCommentsQuerySchema = z.object({
  cursor: z.string().uuid('Cursor paginasi tidak valid.').optional(),
});

const createCommentBodySchema = z.object({
  kind: z.enum([CommentKind.DUKUNGAN, CommentKind.SARAN], {
    error: 'Pilih jenis komentar DUKUNGAN atau SARAN.',
  }),
  content: z
    .string({ error: 'Isi komentar wajib diisi.' })
    .trim()
    .min(1, 'Isi komentar tidak boleh kosong.')
    .max(
      APP_CONFIG.COMMENT_MAX_CHARS,
      `Isi komentar maksimal ${APP_CONFIG.COMMENT_MAX_CHARS} karakter.`,
    ),
});

export const postCommentsRouter = Router();

postCommentsRouter.get(
  '/:id/comments',
  requireAuth,
  validate({ params: idParamsSchema, query: listCommentsQuerySchema }),
  handleListPostComments,
);

postCommentsRouter.post(
  '/:id/comments',
  requireAuth,
  validate({ params: idParamsSchema, body: createCommentBodySchema }),
  handleCreatePostComment,
);

export const commentsRouter = Router();

commentsRouter.delete(
  '/:id',
  requireAuth,
  validate({ params: idParamsSchema }),
  handleDeleteComment,
);
