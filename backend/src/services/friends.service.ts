import { FriendshipStatus } from '@prisma/client';
import { APP_CONFIG } from '../lib/config';
import {
  BadRequestError,
  ConflictError,
  ForbiddenError,
  NotFoundError,
} from '../lib/errors';
import { prisma } from '../lib/prisma';
import {
  formatPostResponse,
  getViewerContext,
  POST_INCLUDE,
} from './posts.helpers';

export type RelationStatus = 'NONE' | 'PENDING_OUT' | 'PENDING_IN' | 'FRIENDS';

function makePairKey(a: string, b: string): string {
  return a < b ? `${a}:${b}` : `${b}:${a}`;
}

function formatPublicUser(
  user: {
    id: string;
    profile: {
      username: string;
      bio: string;
      city: string;
      avatarUrl: string | null;
      showCondition: boolean;
      showCity: boolean;
      isPrivate: boolean;
    } | null;
    conditions: { condition: string }[];
  },
  isSelf = false,
) {
  const p = user.profile;
  const showCity = isSelf || (p?.showCity ?? false);
  const showCondition = isSelf || (p?.showCondition ?? false);

  return {
    id: user.id,
    username: p?.username ?? 'pengguna',
    bio: p?.bio ?? '',
    city: showCity ? (p?.city ?? '') : '',
    avatarUrl: p?.avatarUrl ?? null,
    conditions: showCondition
      ? user.conditions.map((c) => c.condition)
      : ([] as string[]),
    isPrivate: p?.isPrivate ?? false,
    showCity: p?.showCity ?? false,
    showCondition: p?.showCondition ?? false,
  };
}

export async function listFriends(viewerId: string) {
  const ctx = await getViewerContext(viewerId);
  const rows = await prisma.friendship.findMany({
    where: {
      OR: [{ requesterId: viewerId }, { addresseeId: viewerId }],
    },
    include: {
      requester: {
        select: {
          id: true,
          profile: {
            select: {
              username: true,
              bio: true,
              city: true,
              avatarUrl: true,
              showCondition: true,
              showCity: true,
              isPrivate: true,
            },
          },
          conditions: { select: { condition: true } },
        },
      },
      addressee: {
        select: {
          id: true,
          profile: {
            select: {
              username: true,
              bio: true,
              city: true,
              avatarUrl: true,
              showCondition: true,
              showCity: true,
              isPrivate: true,
            },
          },
          conditions: { select: { condition: true } },
        },
      },
    },
    orderBy: { createdAt: 'desc' },
  });

  const friends: unknown[] = [];
  const incomingRequests: unknown[] = [];
  const outgoingRequests: unknown[] = [];

  for (const row of rows) {
    const isRequester = row.requesterId === viewerId;
    const other = isRequester ? row.addressee : row.requester;
    if (ctx.blockedUserIds.includes(other.id)) continue;

    if (row.status === FriendshipStatus.ACCEPTED) {
      friends.push({
        friendshipId: row.id,
        status: 'FRIENDS' as RelationStatus,
        user: formatPublicUser(other),
        createdAt: row.createdAt,
      });
    } else if (isRequester) {
      outgoingRequests.push({
        friendshipId: row.id,
        status: 'PENDING_OUT' as RelationStatus,
        user: formatPublicUser(other),
        createdAt: row.createdAt,
      });
    } else {
      incomingRequests.push({
        friendshipId: row.id,
        status: 'PENDING_IN' as RelationStatus,
        user: formatPublicUser(other),
        createdAt: row.createdAt,
      });
    }
  }

  return { friends, incomingRequests, outgoingRequests };
}

export async function sendFriendRequest(viewerId: string, targetUserId: string) {
  if (viewerId === targetUserId) {
    throw new BadRequestError(
      'Tidak dapat mengirim permintaan teman ke diri sendiri.',
    );
  }

  const [ctx, target] = await Promise.all([
    getViewerContext(viewerId),
    prisma.user.findUnique({
      where: { id: targetUserId },
      select: { id: true },
    }),
  ]);

  if (!target || ctx.blockedUserIds.includes(targetUserId)) {
    throw new NotFoundError('Pengguna tidak ditemukan.');
  }

  const pairKey = makePairKey(viewerId, targetUserId);
  const existing = await prisma.friendship.findUnique({
    where: { pairKey },
    select: { id: true, status: true },
  });

  if (existing) {
    if (existing.status === FriendshipStatus.ACCEPTED) {
      throw new ConflictError('Kalian sudah berteman.');
    }
    throw new ConflictError('Permintaan pertemanan sudah ada.');
  }

  const created = await prisma.friendship.create({
    data: {
      requesterId: viewerId,
      addresseeId: targetUserId,
      pairKey,
      status: FriendshipStatus.PENDING,
    },
    select: { id: true, status: true, createdAt: true },
  });

  return {
    friendship: {
      id: created.id,
      userId: targetUserId,
      status: 'PENDING_OUT' as RelationStatus,
      createdAt: created.createdAt,
    },
  };
}

export async function acceptFriendRequest(
  viewerId: string,
  friendshipId: string,
) {
  const row = await prisma.friendship.findUnique({
    where: { id: friendshipId },
    select: { id: true, addresseeId: true, status: true },
  });

  if (!row) {
    throw new NotFoundError('Permintaan pertemanan tidak ditemukan.');
  }
  if (row.addresseeId !== viewerId) {
    throw new ForbiddenError(
      'Anda tidak memiliki izin untuk menerima permintaan ini.',
    );
  }
  if (row.status !== FriendshipStatus.PENDING) {
    throw new BadRequestError('Permintaan pertemanan sudah diproses.');
  }

  await prisma.friendship.update({
    where: { id: friendshipId },
    data: { status: FriendshipStatus.ACCEPTED },
  });

  return { friendship: { id: friendshipId, status: 'FRIENDS' as RelationStatus } };
}

export async function rejectFriendRequest(
  viewerId: string,
  friendshipId: string,
) {
  const row = await prisma.friendship.findUnique({
    where: { id: friendshipId },
    select: { id: true, addresseeId: true, status: true },
  });

  if (!row) {
    throw new NotFoundError('Permintaan pertemanan tidak ditemukan.');
  }
  if (row.addresseeId !== viewerId) {
    throw new ForbiddenError(
      'Anda tidak memiliki izin untuk menolak permintaan ini.',
    );
  }

  await prisma.friendship.delete({ where: { id: friendshipId } });
  return { rejectedId: friendshipId };
}

export async function removeFriendOrCancel(viewerId: string, targetUserId: string) {
  const pairKey = makePairKey(viewerId, targetUserId);
  const existing = await prisma.friendship.findUnique({
    where: { pairKey },
    select: { id: true },
  });

  if (!existing) {
    throw new NotFoundError('Hubungan pertemanan tidak ditemukan.');
  }

  await prisma.friendship.delete({ where: { id: existing.id } });
  return { removedUserId: targetUserId };
}

export async function getUserProfile(viewerId: string, targetUserId: string) {
  const ctx = await getViewerContext(viewerId);
  if (ctx.blockedUserIds.includes(targetUserId)) {
    throw new NotFoundError('Pengguna tidak ditemukan.');
  }

  const pairKey = makePairKey(viewerId, targetUserId);
  const [target, friendship, friendCount] = await Promise.all([
    prisma.user.findUnique({
      where: { id: targetUserId },
      select: {
        id: true,
        createdAt: true,
        profile: {
          select: {
            username: true,
            bio: true,
            city: true,
            avatarUrl: true,
            showCondition: true,
            showCity: true,
            isPrivate: true,
          },
        },
        conditions: { select: { condition: true } },
        roomMemberships: {
          take: 5,
          select: {
            room: { select: { name: true } },
          },
        },
        _count: {
          select: {
            posts: {
              where: { deletedAt: null, isAnonymous: false },
            },
          },
        },
      },
    }),
    viewerId === targetUserId
      ? Promise.resolve(null)
      : prisma.friendship.findUnique({
          where: { pairKey },
          select: { id: true, requesterId: true, status: true },
        }),
    prisma.friendship.count({
      where: {
        status: FriendshipStatus.ACCEPTED,
        OR: [{ requesterId: targetUserId }, { addresseeId: targetUserId }],
      },
    }),
  ]);

  if (!target) {
    throw new NotFoundError('Pengguna tidak ditemukan.');
  }

  let friendshipStatus: RelationStatus = 'NONE';
  if (friendship) {
    if (friendship.status === FriendshipStatus.ACCEPTED) {
      friendshipStatus = 'FRIENDS';
    } else if (friendship.requesterId === viewerId) {
      friendshipStatus = 'PENDING_OUT';
    } else {
      friendshipStatus = 'PENDING_IN';
    }
  }

  const isSelf = viewerId === targetUserId;
  const formatted = formatPublicUser(target, isSelf);

  // D-02: Akun privat menyembunyikan detail bio/kondisi/kota dari non-teman.
  const canViewDetails =
    isSelf || !formatted.isPrivate || friendshipStatus === 'FRIENDS';

  return {
    user: {
      ...formatted,
      joinedAt: target.createdAt,
      bio: canViewDetails ? formatted.bio : '',
      city: canViewDetails ? formatted.city : '',
      conditions: canViewDetails ? formatted.conditions : ([] as string[]),
      friendCount: canViewDetails ? friendCount : 0,
      postCount: canViewDetails ? target._count.posts : 0,
      rooms: canViewDetails
        ? target.roomMemberships.map((m) => m.room.name)
        : ([] as string[]),
      friendshipStatus,
      friendshipId: friendship?.id ?? null,
    },
  };
}

export async function listUserPosts(
  viewerId: string,
  targetUserId: string,
  cursor?: string,
) {
  const ctx = await getViewerContext(viewerId);
  if (ctx.blockedUserIds.includes(targetUserId)) {
    throw new NotFoundError('Pengguna tidak ditemukan.');
  }

  const target = await prisma.user.findUnique({
    where: { id: targetUserId },
    select: {
      id: true,
      profile: { select: { isPrivate: true } },
    },
  });
  if (!target) {
    throw new NotFoundError('Pengguna tidak ditemukan.');
  }

  const isSelf = viewerId === targetUserId;
  const isPrivate = target.profile?.isPrivate ?? false;
  if (!isSelf && isPrivate && !ctx.friendIds.includes(targetUserId)) {
    return { posts: [], nextCursor: null };
  }

  if (cursor) {
    const cursorPost = await prisma.post.findUnique({
      where: { id: cursor },
      select: { id: true },
    });
    if (!cursorPost) {
      throw new BadRequestError('Cursor paginasi tidak valid.');
    }
  }

  const limit = APP_CONFIG.FEED_PAGE_SIZE;
  const rows = await prisma.post.findMany({
    where: {
      authorId: targetUserId,
      deletedAt: null,
      isAnonymous: false,
    },
    include: POST_INCLUDE,
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
    take: limit + 1,
    ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
  });

  const hasMore = rows.length > limit;
  const pageItems = hasMore ? rows.slice(0, limit) : rows;
  const nextCursor = hasMore ? pageItems[pageItems.length - 1].id : null;

  return {
    posts: pageItems.map((p) => formatPostResponse(p, viewerId)),
    nextCursor,
  };
}

export async function blockUser(viewerId: string, targetUserId: string) {
  if (viewerId === targetUserId) {
    throw new BadRequestError('Tidak dapat memblokir diri sendiri.');
  }

  const target = await prisma.user.findUnique({
    where: { id: targetUserId },
    select: { id: true },
  });
  if (!target) {
    throw new NotFoundError('Pengguna tidak ditemukan.');
  }

  const pairKey = makePairKey(viewerId, targetUserId);
  await prisma.$transaction([
    prisma.block.upsert({
      where: {
        blockerId_blockedId: { blockerId: viewerId, blockedId: targetUserId },
      },
      create: { blockerId: viewerId, blockedId: targetUserId },
      update: {},
    }),
    prisma.friendship.deleteMany({
      where: { pairKey },
    }),
  ]);

  return { userId: targetUserId, isBlocked: true };
}

export async function unblockUser(viewerId: string, targetUserId: string) {
  await prisma.block.deleteMany({
    where: { blockerId: viewerId, blockedId: targetUserId },
  });
  return { userId: targetUserId, isBlocked: false };
}

export async function searchUsers(viewerId: string, query: string) {
  const ctx = await getViewerContext(viewerId);
  const q = query.trim().toLowerCase();

  const users = await prisma.user.findMany({
    where: {
      id: {
        notIn: [viewerId, ...ctx.blockedUserIds],
      },
      profile: {
        is: {
          username: { contains: q },
        },
      },
    },
    select: {
      id: true,
      profile: {
        select: {
          username: true,
          bio: true,
          city: true,
          avatarUrl: true,
          showCondition: true,
          showCity: true,
          isPrivate: true,
        },
      },
      conditions: { select: { condition: true } },
    },
    take: 20,
  });

  const friendships = await prisma.friendship.findMany({
    where: {
      OR: [{ requesterId: viewerId }, { addresseeId: viewerId }],
    },
    select: { id: true, requesterId: true, addresseeId: true, status: true },
  });

  const relationMap = new Map<string, RelationStatus>();
  for (const f of friendships) {
    const otherId = f.requesterId === viewerId ? f.addresseeId : f.requesterId;
    if (f.status === FriendshipStatus.ACCEPTED) {
      relationMap.set(otherId, 'FRIENDS');
    } else if (f.requesterId === viewerId) {
      relationMap.set(otherId, 'PENDING_OUT');
    } else {
      relationMap.set(otherId, 'PENDING_IN');
    }
  }

  return {
    users: users.map((u) => ({
      ...formatPublicUser(u),
      friendshipStatus: relationMap.get(u.id) ?? ('NONE' as RelationStatus),
    })),
  };
}
