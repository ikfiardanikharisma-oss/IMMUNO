import { NextFunction, Request, Response } from 'express';
import { sendSuccess } from '../lib/response';
import {
  createPostComment,
  deleteComment,
  listPostComments,
} from '../services/comments.service';

export async function handleListPostComments(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const cursor =
      typeof req.query.cursor === 'string' ? req.query.cursor : undefined;
    const result = await listPostComments({
      postId: String(req.params.id),
      viewerId: req.authUser!.id,
      cursor,
    });
    sendSuccess(res, result, 'Daftar komentar termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleCreatePostComment(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await createPostComment({
      postId: String(req.params.id),
      viewerId: req.authUser!.id,
      kind: req.body.kind,
      content: req.body.content,
    });
    sendSuccess(res, result, 'Komentar berhasil dikirim.', 201);
  } catch (err) {
    next(err);
  }
}

export async function handleDeleteComment(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await deleteComment(
      String(req.params.id),
      req.authUser!.id,
    );
    sendSuccess(res, result, 'Komentar berhasil dihapus.');
  } catch (err) {
    next(err);
  }
}
