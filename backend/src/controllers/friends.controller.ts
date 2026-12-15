import { NextFunction, Request, Response } from 'express';
import { sendSuccess } from '../lib/response';
import { updateOwnProfile } from '../services/auth.service';
import {
  acceptFriendRequest,
  blockUser,
  getUserProfile,
  listFriends,
  listUserPosts,
  rejectFriendRequest,
  removeFriendOrCancel,
  searchUsers,
  sendFriendRequest,
  unblockUser,
} from '../services/friends.service';

export async function handleListFriends(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await listFriends(req.authUser!.id);
    sendSuccess(res, result, 'Daftar teman termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleSendFriendRequest(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await sendFriendRequest(req.authUser!.id, req.body.userId);
    sendSuccess(res, result, 'Permintaan pertemanan terkirim.', 201);
  } catch (err) {
    next(err);
  }
}

export async function handleAcceptFriendRequest(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await acceptFriendRequest(
      req.authUser!.id,
      String(req.params.id),
    );
    sendSuccess(res, result, 'Permintaan pertemanan diterima.');
  } catch (err) {
    next(err);
  }
}

export async function handleRejectFriendRequest(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await rejectFriendRequest(
      req.authUser!.id,
      String(req.params.id),
    );
    sendSuccess(res, result, 'Permintaan pertemanan ditolak.');
  } catch (err) {
    next(err);
  }
}

export async function handleRemoveFriend(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await removeFriendOrCancel(
      req.authUser!.id,
      String(req.params.userId),
    );
    sendSuccess(res, result, 'Hubungan pertemanan dihapus.');
  } catch (err) {
    next(err);
  }
}

export async function handleUpdateMyProfile(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const user = await updateOwnProfile(req.authUser!.id, {
      city: req.body.city,
      conditions: req.body.conditions,
    });
    sendSuccess(res, { user }, 'Profil berhasil diperbarui.');
  } catch (err) {
    next(err);
  }
}

export async function handleGetUserProfile(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await getUserProfile(
      req.authUser!.id,
      String(req.params.id),
    );
    sendSuccess(res, result, 'Profil pengguna termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleListUserPosts(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const cursor =
      typeof req.query.cursor === 'string' ? req.query.cursor : undefined;
    const result = await listUserPosts(
      req.authUser!.id,
      String(req.params.id),
      cursor,
    );
    sendSuccess(res, result, 'Daftar postingan pengguna termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleBlockUser(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await blockUser(req.authUser!.id, String(req.params.id));
    sendSuccess(res, result, 'Pengguna diblokir.');
  } catch (err) {
    next(err);
  }
}

export async function handleUnblockUser(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await unblockUser(req.authUser!.id, String(req.params.id));
    sendSuccess(res, result, 'Blokir pengguna dibuka.');
  } catch (err) {
    next(err);
  }
}

export async function handleSearchUsers(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await searchUsers(req.authUser!.id, String(req.query.q ?? ''));
    sendSuccess(res, result, 'Hasil pencarian pengguna termuat.');
  } catch (err) {
    next(err);
  }
}
