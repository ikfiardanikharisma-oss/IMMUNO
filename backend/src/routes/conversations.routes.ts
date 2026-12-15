import { Router } from 'express';
import { z } from 'zod';
import {
  handleCreateConversation,
  handleGetUnreadCount,
  handleListConversations,
  handleListMessages,
} from '../controllers/conversations.controller';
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
