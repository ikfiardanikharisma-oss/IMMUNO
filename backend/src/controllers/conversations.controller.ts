import { NextFunction, Request, Response } from 'express';
import { sendSuccess } from '../lib/response';
import {
  createOrGetConversation,
  getUnreadMessageCount,
  listConversations,
  listMessages,
  sendMessage,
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

export async function handleListMessages(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const cursor =
      typeof req.query.cursor === 'string' ? req.query.cursor : undefined;
    const result = await listMessages({
      conversationId: String(req.params.id),
      viewerId: req.authUser!.id,
      cursor,
    });
    sendSuccess(res, result, 'Daftar pesan termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleSendMessage(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await sendMessage({
      conversationId: String(req.params.id),
      viewerId: req.authUser!.id,
      content: req.body.content,
    });
    sendSuccess(res, result, 'Pesan terkirim.', 201);
  } catch (err) {
    next(err);
  }
}
