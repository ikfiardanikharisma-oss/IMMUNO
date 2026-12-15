import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import { env } from './lib/env';
import { sendSuccess } from './lib/response';
import { errorHandler, notFoundHandler } from './middlewares/error.middleware';
import { authRouter } from './routes/auth.routes';
import {
  bookmarksRouter,
  postBookmarksRouter,
  searchRouter,
} from './routes/bookmarks.routes';
import { commentsRouter, postCommentsRouter } from './routes/comments.routes';
import { conversationsRouter } from './routes/conversations.routes';
import { friendsRouter } from './routes/friends.routes';
import { postsRouter } from './routes/posts.routes';
import { roomsRouter } from './routes/rooms.routes';
import { usersRouter } from './routes/users.routes';

export function createApp() {
  const app = express();

  app.use(helmet());
  app.use(
    cors({
      origin: env.CORS_ORIGIN === '*' ? true : env.CORS_ORIGIN.split(','),
      credentials: true,
    }),
  );
  app.use(express.json({ limit: '1mb' }));

  app.get('/api/v1/health', (_req, res) => {
    sendSuccess(res, { status: 'ok' }, 'Immuno API berjalan.');
  });

  app.use('/api/v1/auth', authRouter);
  app.use('/api/v1/posts', postsRouter);
  app.use('/api/v1/posts', postBookmarksRouter);
  app.use('/api/v1/posts', postCommentsRouter);
  app.use('/api/v1/bookmarks', bookmarksRouter);
  app.use('/api/v1/search', searchRouter);
  app.use('/api/v1/comments', commentsRouter);
  app.use('/api/v1/conversations', conversationsRouter);
  app.use('/api/v1/friends', friendsRouter);
  app.use('/api/v1/users', usersRouter);
  app.use('/api/v1/rooms', roomsRouter);

  app.use(notFoundHandler);
  app.use(errorHandler);

  return app;
}
