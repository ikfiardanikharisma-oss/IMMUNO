import { Prisma } from '@prisma/client';
import { APP_CONFIG } from '../lib/config';
import { BadRequestError, NotFoundError } from '../lib/errors';
import { prisma } from '../lib/prisma';
import {
  canViewPost,
  formatPostResponse,
  getViewerContext,
  POST_INCLUDE,
} from './posts.helpers';

function buildVisibilityFilter(ctx: {
  viewerId: string;
  blockedUserIds: string[];
  friendIds: string[];
}): Prisma.PostWhereInput {
  return {
    deletedAt: null,
    ...(ctx.blockedUserIds.length > 0
      ? { authorId: { notIn: ctx.blockedUserIds } }
      : {}),
    OR: [
      { authorId: ctx.viewerId },
      ...(ctx.friendIds.length > 0 ? [{ authorId: { in: ctx.friendIds } }] : []),
      { author: { profile: { is: { isPrivate: false } } } },
    ],
  };
}

export async function setBookmark(
  postId: string,
  viewerId: string,
  active: boolean,
) {
  const ctx = await getViewerContext(viewerId);
  const post = await prisma.post.findUnique({
    where: { id: postId },
    select: {
      id: true,
      authorId: true,
      deletedAt: true,
      author: {
        select: {
          id: true,
          profile: {
            select: {
              username: true,
              avatarUrl: true,
              isPrivate: true,
            },
          },
        },
      },
    },
  });

  if (!post || !canViewPost(post, ctx)) {
    throw new NotFoundError('Postingan tidak ditemukan.');
  }

  if (active) {
    await prisma.bookmark.upsert({
      where: {
        postId_userId: { postId, userId: viewerId },
      },
      create: { postId, userId: viewerId },
      update: {},
    });
  } else {
    await prisma.bookmark.deleteMany({
      where: { postId, userId: viewerId },
    });
  }

  return {
    postId,
    isBookmarked: active,
  };
}

export async function listBookmarks(input: {
  viewerId: string;
  cursor?: string;
}) {
  const ctx = await getViewerContext(input.viewerId);

  if (input.cursor) {
    const cursorBookmark = await prisma.bookmark.findFirst({
      where: { id: input.cursor, userId: input.viewerId },
      select: { id: true },
    });
    if (!cursorBookmark) {
      throw new BadRequestError('Cursor paginasi tidak valid.');
    }
  }

  const limit = APP_CONFIG.FEED_PAGE_SIZE;
  const rows = await prisma.bookmark.findMany({
    where: {
      userId: input.viewerId,
      post: buildVisibilityFilter(ctx),
    },
    include: {
      post: {
        include: POST_INCLUDE,
      },
    },
    orderBy: [{ post: { createdAt: 'desc' } }, { id: 'desc' }],
    take: limit + 1,
    ...(input.cursor ? { cursor: { id: input.cursor }, skip: 1 } : {}),
  });

  const hasMore = rows.length > limit;
  const pageItems = hasMore ? rows.slice(0, limit) : rows;
  const nextCursor = hasMore ? pageItems[pageItems.length - 1].id : null;

  return {
    posts: pageItems.map((b) => formatPostResponse(b.post, ctx.viewerId)),
    nextCursor,
  };
}

export async function searchPosts(input: {
  viewerId: string;
  query: string;
  cursor?: string;
}) {
  const ctx = await getViewerContext(input.viewerId);

  if (input.cursor) {
    const cursorPost = await prisma.post.findUnique({
      where: { id: input.cursor },
      select: { id: true },
    });
    if (!cursorPost) {
      throw new BadRequestError('Cursor paginasi tidak valid.');
    }
  }

  const normalizedTag = input.query.trim().toLowerCase().replace(/^#/, '');
  const limit = APP_CONFIG.FEED_PAGE_SIZE;

  const rows = await prisma.post.findMany({
    where: {
      AND: [
        buildVisibilityFilter(ctx),
        {
          OR: [
            { content: { contains: input.query } },
            { tags: { some: { tag: { contains: normalizedTag } } } },
          ],
        },
      ],
    },
    include: POST_INCLUDE,
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
    take: limit + 1,
    ...(input.cursor ? { cursor: { id: input.cursor }, skip: 1 } : {}),
  });

  const hasMore = rows.length > limit;
  const pageItems = hasMore ? rows.slice(0, limit) : rows;
  const nextCursor = hasMore ? pageItems[pageItems.length - 1].id : null;

  return {
    posts: pageItems.map((post) => formatPostResponse(post, ctx.viewerId)),
    nextCursor,
  };
}
