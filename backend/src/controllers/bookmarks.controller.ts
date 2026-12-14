import { NextFunction, Request, Response } from 'express';
import { sendSuccess } from '../lib/response';
import {
  listBookmarks,
  searchPosts,
  setBookmark,
} from '../services/bookmarks.service';

export async function handlePutBookmark(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await setBookmark(
      String(req.params.id),
      req.authUser!.id,
      true,
    );
    sendSuccess(res, result, 'Postingan disimpan.');
  } catch (err) {
    next(err);
  }
}

export async function handleDeleteBookmark(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await setBookmark(
      String(req.params.id),
      req.authUser!.id,
      false,
    );
    sendSuccess(res, result, 'Postingan dihapus dari tersimpan.');
  } catch (err) {
    next(err);
  }
}

export async function handleListBookmarks(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const cursor =
      typeof req.query.cursor === 'string' ? req.query.cursor : undefined;
    const result = await listBookmarks({
      viewerId: req.authUser!.id,
      cursor,
    });
    sendSuccess(res, result, 'Daftar postingan tersimpan termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleSearchPosts(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const q = String(req.query.q ?? '');
    const cursor =
      typeof req.query.cursor === 'string' ? req.query.cursor : undefined;
    const result = await searchPosts({
      viewerId: req.authUser!.id,
      query: q,
      cursor,
    });
    sendSuccess(res, result, 'Hasil pencarian termuat.');
  } catch (err) {
    next(err);
  }
}
