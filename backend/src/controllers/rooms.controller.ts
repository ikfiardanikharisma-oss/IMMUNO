import { NextFunction, Request, Response } from 'express';
import { sendSuccess } from '../lib/response';
import { joinRooms, listRooms } from '../services/rooms.service';

export async function handleListRooms(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const rooms = await listRooms({
      userId: req.authUser!.id,
      scope: typeof req.query.scope === 'string' ? req.query.scope : undefined,
      category:
        typeof req.query.category === 'string' ? req.query.category : undefined,
      q: typeof req.query.q === 'string' ? req.query.q : undefined,
    });
    sendSuccess(res, { rooms }, 'Daftar Ruang termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleJoinRooms(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await joinRooms(req.authUser!.id, req.body.roomIds);
    sendSuccess(res, result, 'Berhasil bergabung ke Ruang pilihan.');
  } catch (err) {
    next(err);
  }
}
