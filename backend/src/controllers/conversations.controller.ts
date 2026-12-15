import { NextFunction, Request, Response } from 'express';
import { sendSuccess } from '../lib/response';
import { listConversations } from '../services/conversations.service';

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
