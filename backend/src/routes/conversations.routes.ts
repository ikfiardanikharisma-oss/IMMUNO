import { Router } from 'express';
import { handleListConversations } from '../controllers/conversations.controller';
import { requireAuth } from '../middlewares/auth.middleware';

export const conversationsRouter = Router();

conversationsRouter.get('/', requireAuth, handleListConversations);
