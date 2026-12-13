import { NextFunction, Request, Response } from 'express';
import { ReactionType } from '@prisma/client';
import { sendSuccess } from '../lib/response';
import {
  createPost,
  getPostDetail,
  listFeedPosts,
  setPostReaction,
} from '../services/posts.service';

export async function handleListFeed(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const feed = req.query.feed === 'rooms' ? 'rooms' : 'for-you';
    const roomId =
      typeof req.query.roomId === 'string' ? req.query.roomId : undefined;
    const cursor =
      typeof req.query.cursor === 'string' ? req.query.cursor : undefined;

    const result = await listFeedPosts({
      viewerId: req.authUser!.id,
      feed,
      roomId,
      cursor,
    });
    sendSuccess(res, result, 'Daftar postingan termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleGetPost(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await getPostDetail(
      String(req.params.id),
      req.authUser!.id,
    );
    sendSuccess(res, result, 'Detail postingan termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleCreatePost(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await createPost({
      authorId: req.authUser!.id,
      roomId: req.body.roomId,
      kind: req.body.kind,
      content: req.body.content,
      isAnonymous: req.body.isAnonymous ?? false,
      media: req.body.media,
    });
    sendSuccess(res, result, 'Postingan berhasil dibuat.', 201);
  } catch (err) {
    next(err);
  }
}

export async function handlePutReaction(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await setPostReaction({
      postId: String(req.params.id),
      userId: req.authUser!.id,
      type: req.body.type as ReactionType,
      active: true,
    });
    sendSuccess(res, result, 'Reaksi ditambahkan.');
  } catch (err) {
    next(err);
  }
}

export async function handleDeleteReaction(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const rawType =
      (req.body?.type as string | undefined) ??
      (req.query.type as string | undefined);
    const result = await setPostReaction({
      postId: String(req.params.id),
      userId: req.authUser!.id,
      type: rawType as ReactionType,
      active: false,
    });
    sendSuccess(res, result, 'Reaksi dibatalkan.');
  } catch (err) {
    next(err);
  }
}
