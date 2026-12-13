import { Router } from 'express';
import { MediaType, PostKind, ReactionType } from '@prisma/client';
import { z } from 'zod';
import {
  handleCreatePost,
  handleDeleteReaction,
  handleGetPost,
  handleListFeed,
  handlePutReaction,
} from '../controllers/posts.controller';
import { APP_CONFIG } from '../lib/config';
import { requireAuth } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const feedQuerySchema = z.object({
  feed: z.enum(['for-you', 'rooms']).optional(),
  roomId: z.string().uuid('ID Ruang tidak valid.').optional(),
  cursor: z.string().uuid('Cursor paginasi tidak valid.').optional(),
});

const postIdParamsSchema = z.object({
  id: z.string().uuid('ID postingan tidak valid.'),
});

const mediaItemSchema = z
  .object({
    type: z.enum([MediaType.IMAGE, MediaType.VIDEO]),
    url: z.string().trim().url('URL media tidak valid.').max(500),
    durationSec: z.number().int().positive().optional(),
  })
  .superRefine((item, ctx) => {
    if (
      item.type === MediaType.VIDEO &&
      item.durationSec !== undefined &&
      item.durationSec > APP_CONFIG.VIDEO_MAX_SECONDS
    ) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['durationSec'],
        message: `Durasi video maksimal ${APP_CONFIG.VIDEO_MAX_SECONDS} detik.`,
      });
    }
  });

const createPostBodySchema = z.object({
  roomId: z.string().uuid('Pilih Ruang tujuan yang valid.'),
  kind: z.enum([PostKind.DIDENGAR, PostKind.SARAN], {
    error: 'Pilih jenis postingan DIDENGAR atau SARAN.',
  }),
  content: z
    .string({ error: 'Isi postingan wajib diisi.' })
    .trim()
    .min(1, 'Isi postingan tidak boleh kosong.')
    .max(
      APP_CONFIG.POST_MAX_CHARS,
      `Isi postingan maksimal ${APP_CONFIG.POST_MAX_CHARS} karakter.`,
    ),
  isAnonymous: z.boolean().optional().default(false),
  media: z
    .array(mediaItemSchema)
    .optional()
    .superRefine((items, ctx) => {
      if (!items || items.length === 0) return;
      const images = items.filter((i) => i.type === MediaType.IMAGE);
      const videos = items.filter((i) => i.type === MediaType.VIDEO);
      if (images.length > 0 && videos.length > 0) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          message: 'Foto dan video tidak dapat digabung dalam satu postingan.',
        });
      }
      if (images.length > APP_CONFIG.MAX_PHOTOS_PER_POST) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          message: `Maksimal ${APP_CONFIG.MAX_PHOTOS_PER_POST} foto per postingan.`,
        });
      }
      if (videos.length > APP_CONFIG.MAX_VIDEOS_PER_POST) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          message: `Maksimal ${APP_CONFIG.MAX_VIDEOS_PER_POST} video per postingan.`,
        });
      }
    }),
});

const reactionTypeSchema = z.enum(
  [ReactionType.PELUK, ReactionType.SEMANGAT],
  { error: 'Jenis reaksi harus PELUK atau SEMANGAT.' },
);

const putReactionBodySchema = z.object({
  type: reactionTypeSchema,
});

const deleteReactionBodySchema = z
  .object({
    type: reactionTypeSchema.optional(),
  })
  .optional();

export const postsRouter = Router();

postsRouter.get(
  '/',
  requireAuth,
  validate({ query: feedQuerySchema }),
  handleListFeed,
);

postsRouter.get(
  '/:id',
  requireAuth,
  validate({ params: postIdParamsSchema }),
  handleGetPost,
);

postsRouter.post(
  '/',
  requireAuth,
  validate({ body: createPostBodySchema }),
  handleCreatePost,
);

postsRouter.put(
  '/:id/reaction',
  requireAuth,
  validate({ params: postIdParamsSchema, body: putReactionBodySchema }),
  handlePutReaction,
);

postsRouter.delete(
  '/:id/reaction',
  requireAuth,
  validate({
    params: postIdParamsSchema,
    body: deleteReactionBodySchema,
  }),
  (req, res, next) => {
    const rawType = req.body?.type ?? req.query.type;
    const parsed = reactionTypeSchema.safeParse(rawType);
    if (!parsed.success) {
      next(parsed.error);
      return;
    }
    if (req.body && typeof req.body === 'object') {
      req.body.type = parsed.data;
    } else {
      req.query.type = parsed.data;
    }
    handleDeleteReaction(req, res, next);
  },
);
