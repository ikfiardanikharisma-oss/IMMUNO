import { FriendshipStatus, MessageType } from '@prisma/client';
import { APP_CONFIG } from '../lib/config';
import {
  BadRequestError,
  ForbiddenError,
  NotFoundError,
} from '../lib/errors';
import { prisma } from '../lib/prisma';
import { getViewerContext } from './posts.helpers';

export function canonicalPair(a: string, b: string): [string, string] {
  return a < b ? [a, b] : [b, a];
}

export async function listConversations(viewerId: string) {
  const ctx = await getViewerContext(viewerId);

  const rows = await prisma.conversation.findMany({
    where: {
      OR: [{ userAId: viewerId }, { userBId: viewerId }],
    },
    include: {
      userA: {
        select: {
          id: true,
          profile: { select: { username: true, avatarUrl: true } },
        },
      },
      userB: {
        select: {
          id: true,
          profile: { select: { username: true, avatarUrl: true } },
        },
      },
      messages: {
        orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
        take: 1,
        select: {
          id: true,
          senderId: true,
          content: true,
          type: true,
          createdAt: true,
        },
      },
    },
  });

  const visibleRows = rows.filter((c) => {
    const peerId = c.userAId === viewerId ? c.userBId : c.userAId;
    return !ctx.blockedUserIds.includes(peerId);
  });

  const unreadGroups = await prisma.message.groupBy({
    by: ['conversationId'],
    where: {
      conversationId: { in: visibleRows.map((c) => c.id) },
      senderId: { not: viewerId },
      readAt: null,
    },
    _count: { _all: true },
  });

  const unreadByConv = new Map<string, number>();
  for (const g of unreadGroups) {
    unreadByConv.set(g.conversationId, g._count._all);
  }

  const formatted = visibleRows.map((c) => {
    const peerUser = c.userAId === viewerId ? c.userB : c.userA;
    const last = c.messages[0] ?? null;
    const sortTime = last?.createdAt ?? c.updatedAt;

    return {
      id: c.id,
      peer: {
        id: peerUser.id,
        username: peerUser.profile?.username ?? 'pengguna',
        avatarUrl: peerUser.profile?.avatarUrl ?? null,
      },
      lastMessage: last
        ? {
            id: last.id,
            senderId: last.senderId,
            content: last.content ?? '',
            createdAt: last.createdAt,
          }
        : null,
      unreadCount: unreadByConv.get(c.id) ?? 0,
      updatedAt: sortTime,
    };
  });

  formatted.sort(
    (a, b) => new Date(b.updatedAt).getTime() - new Date(a.updatedAt).getTime(),
  );

  return { conversations: formatted };
}

export async function createOrGetConversation(
  viewerId: string,
  targetUserId: string,
) {
  if (viewerId === targetUserId) {
    throw new BadRequestError(
      'Tidak dapat memulai percakapan dengan diri sendiri.',
    );
  }

  const ctx = await getViewerContext(viewerId);
  if (ctx.blockedUserIds.includes(targetUserId)) {
    throw new NotFoundError('Pengguna tidak ditemukan.');
  }

  const target = await prisma.user.findUnique({
    where: { id: targetUserId },
    select: {
      id: true,
      profile: { select: { username: true, avatarUrl: true } },
    },
  });
  if (!target) {
    throw new NotFoundError('Pengguna tidak ditemukan.');
  }

  const [userAId, userBId] = canonicalPair(viewerId, targetUserId);
  const pairKey = `${userAId}:${userBId}`;
  const friendship = await prisma.friendship.findUnique({
    where: { pairKey },
    select: { status: true },
  });

  if (!friendship || friendship.status !== FriendshipStatus.ACCEPTED) {
    throw new ForbiddenError('Chat hanya dapat dilakukan dengan teman.');
  }

  const conversation = await prisma.conversation.upsert({
    where: { userAId_userBId: { userAId, userBId } },
    create: { userAId, userBId },
    update: {},
    select: { id: true, updatedAt: true },
  });

  const unreadCount = await prisma.message.count({
    where: {
      conversationId: conversation.id,
      senderId: { not: viewerId },
      readAt: null,
    },
  });

  return {
    conversation: {
      id: conversation.id,
      peer: {
        id: target.id,
        username: target.profile?.username ?? 'pengguna',
        avatarUrl: target.profile?.avatarUrl ?? null,
      },
      lastMessage: null,
      unreadCount,
      updatedAt: conversation.updatedAt,
    },
  };
}

export async function getUnreadMessageCount(viewerId: string) {
  const ctx = await getViewerContext(viewerId);
  const unreadCount = await prisma.message.count({
    where: {
      senderId: { not: viewerId },
      readAt: null,
      conversation: {
        OR: [
          {
            userAId: viewerId,
            ...(ctx.blockedUserIds.length > 0
              ? { userBId: { notIn: ctx.blockedUserIds } }
              : {}),
          },
          {
            userBId: viewerId,
            ...(ctx.blockedUserIds.length > 0
              ? { userAId: { notIn: ctx.blockedUserIds } }
              : {}),
          },
        ],
      },
    },
  });
  return { unreadCount };
}

async function loadAccessibleConversation(
  conversationId: string,
  viewerId: string,
) {
  const [ctx, conversation] = await Promise.all([
    getViewerContext(viewerId),
    prisma.conversation.findUnique({
      where: { id: conversationId },
      select: { id: true, userAId: true, userBId: true },
    }),
  ]);

  if (!conversation) {
    throw new NotFoundError('Percakapan tidak ditemukan.');
  }

  const isParticipant =
    conversation.userAId === viewerId || conversation.userBId === viewerId;
  if (!isParticipant) {
    throw new ForbiddenError('Anda bukan peserta percakapan ini.');
  }

  const peerId =
    conversation.userAId === viewerId
      ? conversation.userBId
      : conversation.userAId;
  if (ctx.blockedUserIds.includes(peerId)) {
    throw new ForbiddenError('Percakapan ini tidak dapat diakses karena blokir.');
  }

  return { conversation, peerId };
}

export async function listMessages(input: {
  conversationId: string;
  viewerId: string;
  cursor?: string;
}) {
  const { conversation } = await loadAccessibleConversation(
    input.conversationId,
    input.viewerId,
  );

  if (input.cursor) {
    const cursorMsg = await prisma.message.findFirst({
      where: { id: input.cursor, conversationId: conversation.id },
      select: { id: true },
    });
    if (!cursorMsg) {
      throw new BadRequestError('Cursor paginasi tidak valid.');
    }
  }

  // Tandai pesan lawan bicara sebagai sudah dibaca.
  await prisma.message.updateMany({
    where: {
      conversationId: conversation.id,
      senderId: { not: input.viewerId },
      readAt: null,
    },
    data: { readAt: new Date() },
  });

  const limit = APP_CONFIG.LIST_PAGE_SIZE;
  const rows = await prisma.message.findMany({
    where: { conversationId: conversation.id },
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
    take: limit + 1,
    ...(input.cursor ? { cursor: { id: input.cursor }, skip: 1 } : {}),
    select: {
      id: true,
      conversationId: true,
      senderId: true,
      type: true,
      content: true,
      readAt: true,
      createdAt: true,
    },
  });

  const hasMore = rows.length > limit;
  const pageItems = hasMore ? rows.slice(0, limit) : rows;
  const nextCursor = hasMore ? pageItems[pageItems.length - 1].id : null;

  return {
    messages: pageItems.map((m) => ({
      id: m.id,
      conversationId: m.conversationId,
      senderId: m.senderId,
      isOwnMessage: m.senderId === input.viewerId,
      content: m.content ?? '',
      readAt: m.readAt,
      createdAt: m.createdAt,
    })),
    nextCursor,
  };
}

export async function sendMessage(input: {
  conversationId: string;
  viewerId: string;
  content: string;
}) {
  const { conversation, peerId } = await loadAccessibleConversation(
    input.conversationId,
    input.viewerId,
  );

  const [userAId, userBId] = canonicalPair(input.viewerId, peerId);
  const friendship = await prisma.friendship.findUnique({
    where: { pairKey: `${userAId}:${userBId}` },
    select: { status: true },
  });

  if (!friendship || friendship.status !== FriendshipStatus.ACCEPTED) {
    throw new ForbiddenError('Chat hanya dapat dilakukan dengan teman.');
  }

  const [created] = await prisma.$transaction([
    prisma.message.create({
      data: {
        conversationId: conversation.id,
        senderId: input.viewerId,
        type: MessageType.TEXT,
        content: input.content,
      },
      select: {
        id: true,
        conversationId: true,
        senderId: true,
        content: true,
        readAt: true,
        createdAt: true,
      },
    }),
    prisma.conversation.update({
      where: { id: conversation.id },
      data: { updatedAt: new Date() },
    }),
  ]);

  return {
    message: {
      id: created.id,
      conversationId: created.conversationId,
      senderId: created.senderId,
      isOwnMessage: true,
      content: created.content ?? '',
      readAt: created.readAt,
      createdAt: created.createdAt,
    },
  };
}
