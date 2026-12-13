import { Prisma, RoomCategory } from '@prisma/client';
import { BadRequestError } from '../lib/errors';
import { prisma } from '../lib/prisma';

function parseCategory(raw?: string): RoomCategory | undefined {
  if (!raw || !raw.trim()) return undefined;
  const normalized = raw.trim().toUpperCase().replace(/[\s&]+/g, '_');
  if (normalized === 'KONDISI') return RoomCategory.KONDISI;
  if (normalized === 'GAYA_HIDUP') return RoomCategory.GAYA_HIDUP;
  if (normalized === 'MENTAL') return RoomCategory.MENTAL;
  if (normalized === 'KAMPUS_KERJA') return RoomCategory.KAMPUS_KERJA;
  throw new BadRequestError('Kategori Ruang tidak valid.');
}

export async function listRooms(input: {
  userId: string;
  scope?: string;
  category?: string;
  q?: string;
}) {
  const parsedCategory = parseCategory(input.category);
  const query = input.q?.trim();

  const where: Prisma.RoomWhereInput = {};
  if (parsedCategory) {
    where.category = parsedCategory;
  }
  if (input.scope === 'mine') {
    where.members = { some: { userId: input.userId } };
  }
  if (query) {
    where.OR = [
      { name: { contains: query } },
      { description: { contains: query } },
    ];
  }

  const rooms = await prisma.room.findMany({
    where,
    orderBy: { name: 'asc' },
    include: {
      _count: { select: { members: true, posts: true } },
      members: {
        where: { userId: input.userId },
        select: { role: true, notifyEnabled: true },
      },
    },
  });

  return rooms.map((room) => ({
    id: room.id,
    name: room.name,
    slug: room.slug,
    description: room.description,
    category: room.category,
    coverUrl: room.coverUrl,
    memberCount: room._count.members,
    postCount: room._count.posts,
    isJoined: room.members.length > 0,
    notifyEnabled: room.members[0]?.notifyEnabled ?? false,
  }));
}

export async function joinRooms(userId: string, roomIds: string[]) {
  const uniqueIds = Array.from(new Set(roomIds));
  const existingRooms = await prisma.room.findMany({
    where: { id: { in: uniqueIds } },
    select: { id: true },
  });

  if (existingRooms.length !== uniqueIds.length) {
    throw new BadRequestError('Ada Ruang yang tidak ditemukan.');
  }

  await prisma.roomMember.createMany({
    data: uniqueIds.map((roomId) => ({
      roomId,
      userId,
    })),
    skipDuplicates: true,
  });

  return { joinedRoomIds: uniqueIds };
}
