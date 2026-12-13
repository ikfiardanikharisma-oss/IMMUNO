import { Response } from 'express';
import { FieldError } from './errors';

export function sendSuccess<T>(
  res: Response,
  data: T,
  message = 'Berhasil.',
  statusCode = 200,
): void {
  res.status(statusCode).json({
    success: true,
    data,
    message,
  });
}

export function sendError(
  res: Response,
  statusCode: number,
  message: string,
  errors: FieldError[] = [],
): void {
  res.status(statusCode).json({
    success: false,
    message,
    errors,
  });
}
