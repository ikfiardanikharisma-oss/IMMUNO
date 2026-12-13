import { NextFunction, Request, Response } from 'express';
import jwt from 'jsonwebtoken';
import { env } from '../lib/env';
import { UnauthorizedError } from '../lib/errors';
import { prisma } from '../lib/prisma';

export interface AuthTokenPayload {
  sub: string;
  username: string;
}

declare global {
  namespace Express {
    interface Request {
      authUser?: {
        id: string;
        email: string;
        username: string;
      };
    }
  }
}

export function signAuthToken(payload: AuthTokenPayload): string {
  return jwt.sign(payload, env.JWT_SECRET, {
    expiresIn: env.JWT_EXPIRES_IN as jwt.SignOptions['expiresIn'],
  });
}

export async function requireAuth(
  req: Request,
  _res: Response,
  next: NextFunction,
): Promise<void> {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    next(new UnauthorizedError('Token autentikasi wajib disertakan.'));
    return;
  }

  const token = authHeader.slice('Bearer '.length).trim();
  if (!token) {
    next(new UnauthorizedError('Token autentikasi tidak valid.'));
    return;
  }

  try {
    const decoded = jwt.verify(token, env.JWT_SECRET) as AuthTokenPayload;
    const user = await prisma.user.findUnique({
      where: { id: decoded.sub },
      select: {
        id: true,
        email: true,
        profile: { select: { username: true } },
      },
    });

    if (!user || !user.profile) {
      next(new UnauthorizedError('Sesi pengguna sudah tidak berlaku.'));
      return;
    }

    req.authUser = {
      id: user.id,
      email: user.email,
      username: user.profile.username,
    };
    next();
  } catch {
    next(new UnauthorizedError('Sesi berakhir atau token tidak valid.'));
  }
}
