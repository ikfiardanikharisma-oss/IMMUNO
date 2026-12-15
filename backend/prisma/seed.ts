import 'dotenv/config';
import bcrypt from 'bcryptjs';
import {
  FriendshipStatus,
  MediaType,
  MessageType,
  PostKind,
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

function canonicalPair(a: string, b: string): [string, string] {
  return a < b ? [a, b] : [b, a];
}

async function seedConversationsIfEmpty(): Promise<void> {
  const profiles = await prisma.profile.findMany({
    where: {
      username: { in: ['kupu_ungu', 'rembulan', 'senja_tenang'] },
    },
    select: { userId: true, username: true },
  });
  const byName = new Map(profiles.map((p) => [p.username, p.userId]));
  const kupuId = byName.get('kupu_ungu');
  const rembulanId = byName.get('rembulan');
  const senjaId = byName.get('senja_tenang');
  if (!kupuId || !rembulanId || !senjaId) return;

  const baseMs = Date.now() - 1000 * 60 * 120;

  // 1. kupu_ungu <-> rembulan (7 pesan, 2 terakhir dari rembulan belum dibaca)
  const [remA, remB] = canonicalPair(kupuId, rembulanId);
  const existingRemConv = await prisma.conversation.findUnique({
    where: { userAId_userBId: { userAId: remA, userBId: remB } },
    select: { id: true },
  });
  if (!existingRemConv) {
    const remMessages = [
      { senderId: rembulanId, content: 'Hai kupu_ungu, apa kabar hari ini?', unread: false },
      { senderId: kupuId, content: 'Hai rembulan! Lumayan tenang, baru selesai jalan pagi sebentar.', unread: false },
      { senderId: rembulanId, content: 'Wah senang dengernya, udara pagi memang bikin segar ya.', unread: false },
      { senderId: kupuId, content: 'Iya banget. Kamu sendiri lagi sibuk apa minggu ini?', unread: false },
      { senderId: rembulanId, content: 'Lagi nyicil jurnal harian sambil minum teh hangat.', unread: false },
      { senderId: rembulanId, content: 'Oh iya, nanti kalau sempat cerita lagi ya soal rutinitas pagimu.', unread: true },
      { senderId: rembulanId, content: 'Semangat selalu buat hari ini!', unread: true },
    ];
    await prisma.conversation.create({
      data: {
        userAId: remA,
        userBId: remB,
        messages: {
          create: remMessages.map((m, idx) => {
            const createdAt = new Date(baseMs + idx * 1000 * 60 * 5);
            return {
              senderId: m.senderId,
              type: MessageType.TEXT,
              content: m.content,
              readAt: m.unread ? null : new Date(createdAt.getTime() + 1000 * 30),
              createdAt,
            };
          }),
        },
      },
    });
  }

  // 2. kupu_ungu <-> senja_tenang (3 pesan, sudah dibaca)
  const [senA, senB] = canonicalPair(kupuId, senjaId);
  const existingSenConv = await prisma.conversation.findUnique({
    where: { userAId_userBId: { userAId: senA, userBId: senB } },
    select: { id: true },
  });
  if (!existingSenConv) {
    const senMessages = [
      { senderId: kupuId, content: 'Hai senja_tenang, semangat skripsinya ya!' },
      { senderId: senjaId, content: 'Terima kasih banyak kupu_ungu! Pelan-pelan tapi jalan terus.' },
      { senderId: kupuId, content: 'Jangan lupa istirahat cukup juga di sela nulis.' },
    ];
    await prisma.conversation.create({
      data: {
        userAId: senA,
        userBId: senB,
        messages: {
          create: senMessages.map((m, idx) => {
            const createdAt = new Date(baseMs - 1000 * 60 * 60 + idx * 1000 * 60 * 7);
            return {
              senderId: m.senderId,
              type: MessageType.TEXT,
              content: m.content,
              readAt: new Date(createdAt.getTime() + 1000 * 45),
              createdAt,
            };
          }),
        },
      },
    });
  }
}

async function ensureImagePosts(): Promise<void> {
  const specs = [
    {
      author: 'mentari_pagi',
      roomSlug: 'lupus',
      kind: PostKind.DIDENGAR,
      content: 'Hari ini akhirnya bisa jalan pagi sebentar. Langitnya cerah, rasanya lega sekali.',
      image: 'https://picsum.photos/seed/pagi/800/500',
      hoursAgo: 3,
    },
    {
      author: 'ombak_kecil',
      roomSlug: 'hashimoto',
      kind: PostKind.SARAN,
      content: 'Sarapan favoritku sekarang: oatmeal buah dan teh hangat. Lumayan bikin energi stabil.',
      image: 'https://picsum.photos/seed/sarapan/800/500',
      hoursAgo: 6,
    },
    {
      author: 'fajar_baru',
      roomSlug: 'curhat',
      kind: PostKind.DIDENGAR,
      content: 'Sore ini aku menulis jurnal di taman. Pelan-pelan, tapi aku bangga bisa bertahan.',
      image: 'https://picsum.photos/seed/jurnal/800/500',
      hoursAgo: 9,
    },
    {
      author: 'lintang',
      roomSlug: 'lupus',
      kind: PostKind.SARAN,
      content: 'Tips dariku: siapkan payung dan tabir surya sebelum keluar rumah, kulit jadi lebih aman.',
      image: 'https://picsum.photos/seed/tips/800/500',
      hoursAgo: 12,
    },
  ];

  for (const spec of specs) {
    const profile = await prisma.profile.findUnique({
      where: { username: spec.author },
      select: { userId: true },
    });
    const room = await prisma.room.findFirst({
      where: { slug: spec.roomSlug },
      select: { id: true },
    });
    if (!profile || !room) continue;

    const exists = await prisma.post.findFirst({
      where: { authorId: profile.userId, content: spec.content },
      select: { id: true },
    });
    if (exists) continue;

    await prisma.post.create({
      data: {
        authorId: profile.userId,
        roomId: room.id,
        kind: spec.kind,
        content: spec.content,
        createdAt: new Date(Date.now() - spec.hoursAgo * 60 * 60 * 1000),
        media: {
          create: [{ type: MediaType.IMAGE, url: spec.image, order: 0 }],
        },
      },
    });
  }
}

async function main(): Promise<void> {
  const existingDemo = await prisma.profile.findUnique({
    where: { username: 'kupu_ungu' },
    select: { userId: true },
  });

  if (existingDemo) {
    await seedConversationsIfEmpty();
    await ensureImagePosts();
    console.info('Data seed sudah ada, memastikan percakapan demo tersedia.');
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

  await seedConversationsIfEmpty();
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
