import { NextFunction, Request, Response } from 'express';
import { sendSuccess } from '../lib/response';
import {
  createOrGetConversation,
  getUnreadMessageCount,
  listConversations,
} from '../services/conversations.service';

export async function handleListConversations(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await listConversations(req.authUser!.id);
    sendSuccess(res, result, 'Daftar percakapan termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleCreateConversation(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await createOrGetConversation(
      req.authUser!.id,
      req.body.userId,
    );
    sendSuccess(res, result, 'Percakapan siap digunakan.');
  } catch (err) {
    next(err);
  }
}

export async function handleGetUnreadCount(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await getUnreadMessageCount(req.authUser!.id);
    sendSuccess(res, result, 'Jumlah pesan belum dibaca termuat.');
  } catch (err) {
    next(err);
  }
}
