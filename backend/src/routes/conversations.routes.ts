import { Router } from 'express';
import { z } from 'zod';
import {
  handleCreateConversation,
  handleGetUnreadCount,
  handleListConversations,
} from '../controllers/conversations.controller';
import { requireAuth } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const createConversationBodySchema = z.object({
  userId: z.string().uuid('ID pengguna tidak valid.'),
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
