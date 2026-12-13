import { NextFunction, Request, Response } from 'express';
import { ZodError } from 'zod';
import { AppError, FieldError } from '../lib/errors';
import { sendError } from '../lib/response';

export function notFoundHandler(_req: Request, res: Response): void {
  sendError(res, 404, 'Endpoint tidak ditemukan.');
}

export function errorHandler(
  err: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction,
): void {
  if (err instanceof AppError) {
    sendError(res, err.statusCode, err.message, err.errors);
    return;
  }

  if (err instanceof ZodError) {
    const errors: FieldError[] = err.issues.map((issue) => ({
      field: issue.path.join('.') || 'body',
      message: issue.message,
    }));
    sendError(res, 400, 'Data yang dikirim belum valid.', errors);
    return;
  }

  if (
    typeof err === 'object' &&
    err !== null &&
    'code' in err &&
    (err as { code?: string }).code === 'P2002'
  ) {
    sendError(res, 409, 'Data sudah digunakan oleh akun lain.');
    return;
  }

  console.error('[ERROR]', err instanceof Error ? err.message : 'Unknown error');
  sendError(res, 500, 'Terjadi kendala di server. Coba lagi sebentar ya.');
}
