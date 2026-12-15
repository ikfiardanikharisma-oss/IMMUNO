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
