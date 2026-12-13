import { MediaType, PostKind, Prisma, ReactionType } from '@prisma/client';
import { APP_CONFIG } from '../lib/config';
import {
  BadRequestError,
  ForbiddenError,
  NotFoundError,
} from '../lib/errors';
import { prisma } from '../lib/prisma';
import {
  canViewPost,
  extractHashtags,
  formatPostResponse,
  getViewerContext,
  POST_INCLUDE,
} from './posts.helpers';

export async function listFeedPosts(input: {
  viewerId: string;
  feed: 'for-you' | 'rooms';
  roomId?: string;
  cursor?: string;
}) {
  const ctx = await getViewerContext(input.viewerId);

  const scopeFilter: Prisma.PostWhereInput = input.roomId
    ? { roomId: input.roomId }
    : input.feed === 'rooms'
      ? { roomId: { in: ctx.joinedRoomIds } }
      : {
          OR: [
            { roomId: { in: ctx.joinedRoomIds } },
            { authorId: { in: ctx.friendIds } },
            { authorId: ctx.viewerId },
          ],
        };

  const visibilityFilter: Prisma.PostWhereInput = {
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

  const where: Prisma.PostWhereInput = {
    AND: [scopeFilter, visibilityFilter],
  };

  if (input.cursor) {
    const cursorPost = await prisma.post.findUnique({
      where: { id: input.cursor },
      select: { id: true },
    });
    if (!cursorPost) {
      throw new BadRequestError('Cursor paginasi tidak valid.');
    }
  }

  const limit = APP_CONFIG.FEED_PAGE_SIZE;
  const rows = await prisma.post.findMany({
    where,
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

export async function getPostDetail(postId: string, viewerId: string) {
  const ctx = await getViewerContext(viewerId);
  const post = await prisma.post.findUnique({
    where: { id: postId },
    include: POST_INCLUDE,
  });

  if (!post || !canViewPost(post, ctx)) {
    throw new NotFoundError('Postingan tidak ditemukan.');
  }

  return { post: formatPostResponse(post, viewerId) };
}

export async function createPost(input: {
  authorId: string;
  roomId: string;
  kind: PostKind;
  content: string;
  isAnonymous: boolean;
  media?: { type: MediaType; url: string; durationSec?: number }[];
}) {
  const [room, membership] = await Promise.all([
    prisma.room.findUnique({
      where: { id: input.roomId },
      select: { id: true },
    }),
    prisma.roomMember.findUnique({
      where: {
        roomId_userId: { roomId: input.roomId, userId: input.authorId },
      },
      select: { id: true },
    }),
  ]);

  if (!room) {
    throw new NotFoundError('Ruang tidak ditemukan.');
  }
  if (!membership) {
    throw new ForbiddenError(
      'Kamu harus bergabung ke Ruang ini sebelum membuat postingan.',
    );
  }

  const mediaItems = input.media ?? [];
  const tags = extractHashtags(input.content);

  const created = await prisma.post.create({
    data: {
      authorId: input.authorId,
      roomId: input.roomId,
      kind: input.kind,
      content: input.content.trim(),
      isAnonymous: input.isAnonymous,
      media: mediaItems.length
        ? {
            create: mediaItems.map((m, idx) => ({
              type: m.type,
              url: m.url,
              durationSec: m.durationSec ?? null,
              order: idx,
            })),
          }
        : undefined,
      tags: tags.length
        ? { create: tags.map((tag) => ({ tag })) }
        : undefined,
    },
    include: POST_INCLUDE,
  });

  return { post: formatPostResponse(created, input.authorId) };
}

export async function setPostReaction(input: {
  postId: string;
  userId: string;
  type: ReactionType;
  active: boolean;
}) {
  const ctx = await getViewerContext(input.userId);
  const existingPost = await prisma.post.findUnique({
    where: { id: input.postId },
    include: {
      author: {
        select: {
          id: true,
          profile: { select: { username: true, avatarUrl: true, isPrivate: true } },
        },
      },
    },
  });

  if (!existingPost || !canViewPost(existingPost, ctx)) {
    throw new NotFoundError('Postingan tidak ditemukan.');
  }

  // D-04: Postingan SARAN hanya mendukung reaksi PELUK.
  if (
    input.active &&
    existingPost.kind === PostKind.SARAN &&
    input.type === ReactionType.SEMANGAT
  ) {
    throw new BadRequestError(
      'Reaksi Semangat hanya tersedia untuk postingan Butuh Didengar.',
    );
  }

  if (input.active) {
    await prisma.reaction.upsert({
      where: {
        postId_userId_type: {
          postId: input.postId,
          userId: input.userId,
          type: input.type,
        },
      },
      update: {},
      create: {
        postId: input.postId,
        userId: input.userId,
        type: input.type,
      },
    });
  } else {
    await prisma.reaction.deleteMany({
      where: {
        postId: input.postId,
        userId: input.userId,
        type: input.type,
      },
    });
  }

  const updated = await prisma.post.findUnique({
    where: { id: input.postId },
    include: POST_INCLUDE,
  });

  if (!updated) {
    throw new NotFoundError('Postingan tidak ditemukan.');
  }

  const formatted = formatPostResponse(updated, input.userId);
  return {
    postId: updated.id,
    type: input.type,
    active: input.active,
    reactionCounts: formatted.reactionCounts,
    myReactions: formatted.myReactions,
  };
}
