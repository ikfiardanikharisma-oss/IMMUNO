import { Router } from 'express';
import { z } from 'zod';
import {
  handleJoinRooms,
  handleListRooms,
} from '../controllers/rooms.controller';
import { requireAuth } from '../middlewares/auth.middleware';
import { validate } from '../middlewares/validate.middleware';

const listRoomsQuerySchema = z.object({
  scope: z.enum(['mine', 'explore']).optional(),
  category: z.string().trim().optional(),
  q: z.string().trim().optional(),
});

const joinRoomsBodySchema = z.object({
  roomIds: z
    .array(z.string().uuid('ID Ruang tidak valid.'))
    .min(1, 'Pilih minimal satu Ruang.'),
});

export const roomsRouter = Router();

roomsRouter.get(
  '/',
  requireAuth,
  validate({ query: listRoomsQuerySchema }),
  handleListRooms,
);
roomsRouter.post(
  '/join',
  requireAuth,
  validate({ body: joinRoomsBodySchema }),
  handleJoinRooms,
);
