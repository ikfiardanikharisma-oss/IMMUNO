import {
  FriendshipStatus,
  MediaType,
  PostKind,
  ReactionType,
} from '@prisma/client';
import { prisma } from '../lib/prisma';

export interface ViewerContext {
  viewerId: string;
  blockedUserIds: string[];
  friendIds: string[];
  joinedRoomIds: string[];
}

export interface PostRowWithRelations {
  id: string;
  authorId: string;
  roomId: string;
  kind: PostKind;
  content: string;
  isAnonymous: boolean;
  isPinned: boolean;
  deletedAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
  author: {
    id: string;
    profile: {
      username: string;
      avatarUrl: string | null;
      isPrivate: boolean;
    } | null;
  };
  room: {
    id: string;
    name: string;
    slug: string;
  };
  media: {
    id: string;
    type: MediaType;
    url: string;
    durationSec: number | null;
    order: number;
  }[];
  tags: { tag: string }[];
  reactions: { userId: string; type: ReactionType }[];
  bookmarks: { userId: string }[];
  _count: { comments: number };
}

export const POST_INCLUDE = {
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
  room: {
    select: {
      id: true,
      name: true,
      slug: true,
    },
  },
  media: {
    orderBy: { order: 'asc' as const },
    select: {
      id: true,
      type: true,
      url: true,
      durationSec: true,
      order: true,
    },
  },
  tags: {
    select: { tag: true },
  },
  reactions: {
    select: { userId: true, type: true },
  },
  bookmarks: {
    select: { userId: true },
  },
  _count: {
    select: {
      comments: { where: { deletedAt: null } },
    },
  },
};

export async function getViewerContext(viewerId: string): Promise<ViewerContext> {
  const [blocks, friendships, memberships] = await Promise.all([
    prisma.block.findMany({
      where: { OR: [{ blockerId: viewerId }, { blockedId: viewerId }] },
      select: { blockerId: true, blockedId: true },
    }),
    prisma.friendship.findMany({
      where: {
        status: FriendshipStatus.ACCEPTED,
        OR: [{ requesterId: viewerId }, { addresseeId: viewerId }],
      },
      select: { requesterId: true, addresseeId: true },
    }),
    prisma.roomMember.findMany({
      where: { userId: viewerId },
      select: { roomId: true },
    }),
  ]);

  const blockedUserIds = Array.from(
    new Set(
      blocks.map((b) => (b.blockerId === viewerId ? b.blockedId : b.blockerId)),
    ),
  );
  const friendIds = Array.from(
    new Set(
      friendships.map((f) =>
        f.requesterId === viewerId ? f.addresseeId : f.requesterId,
      ),
    ),
  );
  const joinedRoomIds = memberships.map((m) => m.roomId);

  return { viewerId, blockedUserIds, friendIds, joinedRoomIds };
}

export function canViewPost(
  post: Pick<PostRowWithRelations, 'authorId' | 'deletedAt' | 'author'>,
  ctx: ViewerContext,
): boolean {
  if (post.deletedAt !== null) return false;
  if (ctx.blockedUserIds.includes(post.authorId)) return false;
  if (post.authorId === ctx.viewerId) return true;
  if (post.author.profile?.isPrivate && !ctx.friendIds.includes(post.authorId)) {
    return false;
  }
  return true;
}

export function formatPostResponse(
  post: PostRowWithRelations,
  viewerId: string,
) {
  let pelukCount = 0;
  let semangatCount = 0;
  const myReactions: ReactionType[] = [];

  for (const r of post.reactions) {
    if (r.type === ReactionType.PELUK) pelukCount += 1;
    if (r.type === ReactionType.SEMANGAT) semangatCount += 1;
    if (r.userId === viewerId) myReactions.push(r.type);
  }

  // D-01: Postingan anonim tidak mengirim authorId, username, atau avatarUrl.
  const author = post.isAnonymous
    ? null
    : {
        id: post.author.id,
        username: post.author.profile?.username ?? 'pengguna',
        avatarUrl: post.author.profile?.avatarUrl ?? null,
      };

  return {
    id: post.id,
    roomId: post.roomId,
    room: post.room,
    kind: post.kind,
    content: post.content,
    isAnonymous: post.isAnonymous,
    isOwnPost: post.authorId === viewerId,
    isPinned: post.isPinned,
    author,
    media: post.media,
    tags: post.tags.map((t) => t.tag),
    reactionCounts: {
      PELUK: pelukCount,
      SEMANGAT: semangatCount,
    },
    myReactions,
    isBookmarked: post.bookmarks.some((b) => b.userId === viewerId),
    commentCount: post._count.comments,
    createdAt: post.createdAt,
  };
}

export function extractHashtags(content: string): string[] {
  const matches = content.match(/#[a-zA-Z0-9_]+/g) ?? [];
  return Array.from(new Set(matches.map((tag) => tag.toLowerCase())));
}
