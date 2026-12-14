import { Router } from 'express';
import { z } from 'zod';
import {
  handleAcceptFriendRequest,
  handleListFriends,
  handleRejectFriendRequest,
  handleRemoveFriend,
  handleSendFriendRequest,
} from '../controllers/friends.controller';
import { requireAuth } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const idParamsSchema = z.object({
  id: z.string().uuid('ID tidak valid.'),
});

const userIdParamsSchema = z.object({
  userId: z.string().uuid('ID pengguna tidak valid.'),
});

const sendRequestBodySchema = z.object({
  userId: z.string().uuid('ID pengguna tidak valid.'),
});

export const friendsRouter = Router();

friendsRouter.get('/', requireAuth, handleListFriends);

friendsRouter.post(
  '/requests',
  requireAuth,
  validate({ body: sendRequestBodySchema }),
  handleSendFriendRequest,
);

friendsRouter.post(
  '/requests/:id/accept',
  requireAuth,
  validate({ params: idParamsSchema }),
  handleAcceptFriendRequest,
);

friendsRouter.post(
  '/requests/:id/reject',
  requireAuth,
  validate({ params: idParamsSchema }),
  handleRejectFriendRequest,
);

friendsRouter.delete(
  '/:userId',
  requireAuth,
  validate({ params: userIdParamsSchema }),
  handleRemoveFriend,
);
