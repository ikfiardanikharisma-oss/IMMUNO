import 'dotenv/config';
import bcrypt from 'bcryptjs';
import {
  FriendshipStatus,
  ReactionType,
  RoomRole,
} from '@prisma/client';
import { prisma } from '../src/lib/prisma';
import { APP_CONFIG } from '../src/lib/config';
import {
  LUPUS_RULES,
  SEED_POSTS,
  SEED_ROOMS,
  SEED_USERS,
} from './seedData';

function canonicalPairKey(a: string, b: string): string {
  return a < b ? `${a}:${b}` : `${b}:${a}`;
}

async function main(): Promise<void> {
  const existingDemo = await prisma.profile.findUnique({
    where: { username: 'kupu_ungu' },
    select: { userId: true },
  });

  if (existingDemo) {
    console.info('Data seed sudah ada, melewati proses seed ulang.');
    return;
  }

  const demoPasswordHash = await bcrypt.hash(
    'Immuno123',
    APP_CONFIG.BCRYPT_ROUNDS,
  );

  const userIdByUsername = new Map<string, string>();
  for (const spec of SEED_USERS) {
    const created = await prisma.user.create({
      data: {
        email: spec.email,
        passwordHash: demoPasswordHash,
        profile: {
          create: {
            username: spec.username,
            bio: spec.bio,
            city: spec.city,
            ageRange: spec.ageRange,
            isPrivate: spec.isPrivate ?? false,
          },
        },
        settings: { create: {} },
        conditions: {
          create: spec.conditions.map((condition) => ({ condition })),
        },
      },
    });
    userIdByUsername.set(spec.username, created.id);
  }

  const roomIdBySlug = new Map<string, string>();
  for (const roomSpec of SEED_ROOMS) {
    const created = await prisma.room.create({
      data: {
        name: roomSpec.name,
        slug: roomSpec.slug,
        description: roomSpec.description,
        category: roomSpec.category,
      },
    });
    roomIdBySlug.set(roomSpec.slug, created.id);
  }

  const lupusRoomId = roomIdBySlug.get('lupus')!;
  const hashimotoRoomId = roomIdBySlug.get('hashimoto')!;
  const curhatRoomId = roomIdBySlug.get('curhat')!;

  await prisma.roomRule.createMany({
    data: LUPUS_RULES.map((rule) => ({
      roomId: lupusRoomId,
      order: rule.order,
      title: rule.title,
      body: rule.body,
    })),
  });

  const kupuId = userIdByUsername.get('kupu_ungu')!;
  const adminId = userIdByUsername.get('admin_lupus')!;
  const modId = userIdByUsername.get('moderator_ani')!;

  await prisma.roomMember.createMany({
    data: [
      { roomId: lupusRoomId, userId: kupuId, role: RoomRole.MEMBER },
      { roomId: hashimotoRoomId, userId: kupuId, role: RoomRole.MEMBER },
      { roomId: curhatRoomId, userId: kupuId, role: RoomRole.MEMBER },
      { roomId: lupusRoomId, userId: adminId, role: RoomRole.ADMIN },
      { roomId: lupusRoomId, userId: modId, role: RoomRole.MODERATOR },
      {
        roomId: lupusRoomId,
        userId: userIdByUsername.get('rembulan')!,
        role: RoomRole.MEMBER,
      },
      {
        roomId: lupusRoomId,
        userId: userIdByUsername.get('mentari_pagi')!,
        role: RoomRole.MEMBER,
      },
      {
        roomId: hashimotoRoomId,
        userId: userIdByUsername.get('senja_tenang')!,
        role: RoomRole.MEMBER,
      },
    ],
  });

  const nowMs = Date.now();
  let pinnedLupusPostId: string | null = null;

  for (const postSpec of SEED_POSTS) {
    const authorId = userIdByUsername.get(postSpec.author)!;
    const roomId = roomIdBySlug.get(postSpec.roomSlug)!;
    const createdPost = await prisma.post.create({
      data: {
        authorId,
        roomId,
        kind: postSpec.kind,
        content: postSpec.content,
        isAnonymous: postSpec.isAnonymous ?? false,
        isPinned: postSpec.isPinned ?? false,
        createdAt: new Date(nowMs - postSpec.hoursAgo * 60 * 60 * 1000),
        tags: postSpec.tags.length
          ? { create: postSpec.tags.map((tag) => ({ tag })) }
          : undefined,
        comments: postSpec.comments.length
          ? {
              create: postSpec.comments.map((comment) => ({
                authorId: userIdByUsername.get(comment.author)!,
                kind: comment.kind,
                content: comment.content,
              })),
            }
          : undefined,
      },
    });

    if (postSpec.isPinned && roomId === lupusRoomId) {
      pinnedLupusPostId = createdPost.id;
    }

    if (postSpec.key === 'p2') {
      await prisma.reaction.createMany({
        data: [
          { postId: createdPost.id, userId: kupuId, type: ReactionType.PELUK },
          {
            postId: createdPost.id,
            userId: userIdByUsername.get('senja_tenang')!,
            type: ReactionType.SEMANGAT,
          },
        ],
      });
    }
  }

  if (pinnedLupusPostId) {
    await prisma.room.update({
      where: { id: lupusRoomId },
      data: { pinnedPostId: pinnedLupusPostId },
    });
  }

  const dayMs = 24 * 60 * 60 * 1000;
  const webinar = await prisma.event.create({
    data: {
      roomId: lupusRoomId,
      organizerId: adminId,
      title: 'Webinar "Hidup Seimbang dengan Autoimun"',
      description:
        'Sesi bincang hangat mengenai menjaga ritme istirahat dan membangun dukungan sekitar.',
      startAt: new Date(nowMs + 4 * dayMs),
      locationName: 'Daring via Ruang Video Komunitas',
      locationUrl: 'https://immuno.demo/webinar',
      isOnline: true,
    },
  });

  await prisma.event.create({
    data: {
      roomId: lupusRoomId,
      organizerId: modId,
      title: 'Kopdar Penyintas Surabaya',
      description:
        'Temu sapa santai akhir pekan untuk berkenalan dengan teman senasib.',
      startAt: new Date(nowMs + 11 * dayMs),
      locationName: 'Taman Bungkul, Surabaya',
      locationUrl: 'https://maps.google.com/?q=Taman+Bungkul+Surabaya',
      isOnline: false,
    },
  });

  await prisma.event.create({
    data: {
      roomId: lupusRoomId,
      organizerId: adminId,
      title: 'Sesi Berbagi Cerita (Audio)',
      description: 'Ruang dengar santai untuk berbagi cerita ringan minggu ini.',
      startAt: new Date(nowMs - 5 * dayMs),
      locationName: 'Audio Komunitas',
      isOnline: true,
    },
  });

  await prisma.eventAttendee.createMany({
    data: [
      { eventId: webinar.id, userId: kupuId },
      { eventId: webinar.id, userId: userIdByUsername.get('rembulan')! },
    ],
  });

  const friendships: {
    requester: string;
    addressee: string;
    status: FriendshipStatus;
  }[] = [
    {
      requester: 'kupu_ungu',
      addressee: 'rembulan',
      status: FriendshipStatus.ACCEPTED,
    },
    {
      requester: 'kupu_ungu',
      addressee: 'senja_tenang',
      status: FriendshipStatus.ACCEPTED,
    },
    {
      requester: 'ombak_kecil',
      addressee: 'kupu_ungu',
      status: FriendshipStatus.PENDING,
    },
    {
      requester: 'fajar_baru',
      addressee: 'kupu_ungu',
      status: FriendshipStatus.PENDING,
    },
    {
      requester: 'kupu_ungu',
      addressee: 'lintang',
      status: FriendshipStatus.PENDING,
    },
  ];

  await prisma.friendship.createMany({
    data: friendships.map((f) => {
      const reqId = userIdByUsername.get(f.requester)!;
      const addrId = userIdByUsername.get(f.addressee)!;
      return {
        requesterId: reqId,
        addresseeId: addrId,
        pairKey: canonicalPairKey(reqId, addrId),
        status: f.status,
      };
    }),
  });

  console.info('Seed Immuno berhasil dijalankan.');
}

main()
  .catch((err) => {
    console.error('Seed gagal:', err);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
