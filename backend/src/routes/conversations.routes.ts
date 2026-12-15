import { Router } from 'express';
import { z } from 'zod';
import {
  handleCreateConversation,
  handleGetUnreadCount,
  handleListConversations,
  handleListMessages,
  handleSendMessage,
} from '../controllers/conversations.controller';
import { APP_CONFIG } from '../lib/config';
import { requireAuth } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const createConversationBodySchema = z.object({
  userId: z.string().uuid('ID pengguna tidak valid.'),
});

const conversationIdParamsSchema = z.object({
  id: z.string().uuid('ID percakapan tidak valid.'),
});

const listMessagesQuerySchema = z.object({
  cursor: z.string().uuid('Cursor paginasi tidak valid.').optional(),
});

const sendMessageBodySchema = z.object({
  content: z
    .string({ error: 'Isi pesan wajib diisi.' })
    .trim()
    .min(1, 'Pesan tidak boleh kosong.')
    .max(
      APP_CONFIG.MESSAGE_MAX_CHARS,
      `Pesan maksimal ${APP_CONFIG.MESSAGE_MAX_CHARS} karakter.`,
    ),
});

export const conversationsRouter = Router();

conversationsRouter.get('/', requireAuth, handleListConversations);

conversationsRouter.get('/unread-count', requireAuth, handleGetUnreadCount);

conversationsRouter.post(
  '/',
  requireAuth,
  validate({ body: createConversationBodySchema }),
  handleCreateConversation,
);

conversationsRouter.get(
  '/:id/messages',
  requireAuth,
  validate({ params: conversationIdParamsSchema, query: listMessagesQuerySchema }),
  handleListMessages,
);

conversationsRouter.post(
  '/:id/messages',
  requireAuth,
  validate({ params: conversationIdParamsSchema, body: sendMessageBodySchema }),
  handleSendMessage,
);
