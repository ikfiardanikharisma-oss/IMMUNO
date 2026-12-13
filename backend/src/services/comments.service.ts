import { CommentKind, PostKind, Prisma } from '@prisma/client';
import { APP_CONFIG } from '../lib/config';
import {
  BadRequestError,
  ForbiddenError,
  NotFoundError,
} from '../lib/errors';
import { prisma } from '../lib/prisma';
import { canViewPost, getViewerContext } from './posts.helpers';

const COMMENT_INCLUDE = {
  author: {
    select: {
      id: true,
      profile: {
        select: {
          username: true,
          avatarUrl: true,
        },
      },
    },
  },
} satisfies Prisma.CommentInclude;

type CommentWithAuthor = Prisma.CommentGetPayload<{
  include: typeof COMMENT_INCLUDE;
}>;

function formatCommentResponse(
  comment: CommentWithAuthor,
  viewerId: string,
  postMeta: { authorId: string; isAnonymous: boolean },
) {
  // D-01: Jika penulis postingan anonim ikut berkomentar di postingannya sendiri,
  // identitas penulis komentar juga disembunyikan agar penulis anonim tidak bocor.
  const isAnonymous =
    postMeta.isAnonymous && comment.authorId === postMeta.authorId;

  const author = isAnonymous
    ? null
    : {
        id: comment.author.id,
        username: comment.author.profile?.username ?? 'pengguna',
        avatarUrl: comment.author.profile?.avatarUrl ?? null,
      };

  return {
    id: comment.id,
    postId: comment.postId,
    kind: comment.kind,
    content: comment.content,
    isAnonymous,
    isOwnComment: comment.authorId === viewerId,
    author,
    createdAt: comment.createdAt,
  };
}

async function loadVisiblePost(postId: string, viewerId: string) {
  const [ctx, post] = await Promise.all([
    getViewerContext(viewerId),
    prisma.post.findUnique({
      where: { id: postId },
      select: {
        id: true,
        authorId: true,
        kind: true,
        isAnonymous: true,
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
    }),
  ]);

  if (!post || !canViewPost(post, ctx)) {
    throw new NotFoundError('Postingan tidak ditemukan.');
  }

  return { ctx, post };
}

export async function listPostComments(input: {
  postId: string;
  viewerId: string;
  cursor?: string;
}) {
  const { ctx, post } = await loadVisiblePost(input.postId, input.viewerId);

  if (input.cursor) {
    const cursorComment = await prisma.comment.findFirst({
      where: {
        id: input.cursor,
        postId: input.postId,
        deletedAt: null,
      },
      select: { id: true },
    });
    if (!cursorComment) {
      throw new BadRequestError('Cursor paginasi tidak valid.');
    }
  }

  const limit = APP_CONFIG.LIST_PAGE_SIZE;
  const rows = await prisma.comment.findMany({
    where: {
      postId: input.postId,
      deletedAt: null,
      ...(ctx.blockedUserIds.length > 0
        ? { authorId: { notIn: ctx.blockedUserIds } }
        : {}),
    },
    include: COMMENT_INCLUDE,
    orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
    take: limit + 1,
    ...(input.cursor ? { cursor: { id: input.cursor }, skip: 1 } : {}),
  });

  const hasMore = rows.length > limit;
  const pageItems = hasMore ? rows.slice(0, limit) : rows;
  const nextCursor = hasMore ? pageItems[pageItems.length - 1].id : null;

  return {
    comments: pageItems.map((comment) =>
      formatCommentResponse(comment, ctx.viewerId, {
        authorId: post.authorId,
        isAnonymous: post.isAnonymous,
      }),
    ),
    nextCursor,
  };
}

export async function createPostComment(input: {
  postId: string;
  viewerId: string;
  kind: CommentKind;
  content: string;
}) {
  const { ctx, post } = await loadVisiblePost(input.postId, input.viewerId);

  // D-03 & D-04: Postingan DIDENGAR hanya menerima komentar DUKUNGAN.
  if (post.kind === PostKind.DIDENGAR && input.kind === CommentKind.SARAN) {
    throw new BadRequestError(
      'Postingan "Butuh Didengar" hanya menerima komentar dukungan, bukan saran.',
    );
  }

  const created = await prisma.comment.create({
    data: {
      postId: post.id,
      authorId: ctx.viewerId,
      kind: input.kind,
      content: input.content,
    },
    include: COMMENT_INCLUDE,
  });

  return {
    comment: formatCommentResponse(created, ctx.viewerId, {
      authorId: post.authorId,
      isAnonymous: post.isAnonymous,
    }),
  };
}

export async function deleteComment(commentId: string, viewerId: string) {
  const comment = await prisma.comment.findUnique({
    where: { id: commentId },
    select: {
      id: true,
      authorId: true,
      deletedAt: true,
      post: {
        select: {
          deletedAt: true,
        },
      },
    },
  });

  if (!comment || comment.deletedAt !== null || comment.post.deletedAt !== null) {
    throw new NotFoundError('Komentar tidak ditemukan.');
  }

  if (comment.authorId !== viewerId) {
    throw new ForbiddenError('Anda hanya dapat menghapus komentar milik sendiri.');
  }

  await prisma.comment.update({
    where: { id: commentId },
    data: { deletedAt: new Date() },
  });

  return { deletedId: commentId };
}
