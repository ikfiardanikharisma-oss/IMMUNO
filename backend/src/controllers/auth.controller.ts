import { NextFunction, Request, Response } from 'express';
import { sendSuccess } from '../lib/response';
import {
  changeOwnPassword,
  getOwnProfile,
  loginUser,
  registerUser,
  requestPasswordReset,
  resetPasswordWithToken,
} from '../services/auth.service';

export async function handleRegister(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await registerUser(req.body);
    sendSuccess(res, result, 'Akun berhasil dibuat.', 201);
  } catch (err) {
    next(err);
  }
}

export async function handleLogin(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const result = await loginUser(req.body);
    sendSuccess(res, result, 'Berhasil masuk.');
  } catch (err) {
    next(err);
  }
}

export async function handleGetMe(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    const user = await getOwnProfile(req.authUser!.id);
    sendSuccess(res, { user }, 'Profil akun termuat.');
  } catch (err) {
    next(err);
  }
}

export async function handleForgotPassword(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    await requestPasswordReset(req.body.email);
    sendSuccess(
      res,
      null,
      'Jika email terdaftar, tautan pengaturan ulang kata sandi telah dikirim.',
    );
  } catch (err) {
    next(err);
  }
}

export async function handleResetPassword(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    await resetPasswordWithToken(req.body);
    sendSuccess(res, null, 'Kata sandi berhasil diperbarui.');
  } catch (err) {
    next(err);
  }
}

export async function handleChangePassword(
  req: Request,
  res: Response,
  next: NextFunction,
): Promise<void> {
  try {
    await changeOwnPassword({
      userId: req.authUser!.id,
      currentPassword: req.body.currentPassword,
      newPassword: req.body.newPassword,
    });
    sendSuccess(res, null, 'Kata sandi berhasil diganti.');
  } catch (err) {
    next(err);
  }
}
