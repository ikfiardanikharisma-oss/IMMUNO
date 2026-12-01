import '../models/models.dart';

/// Data event, pertemanan, percakapan, pesan, dan notifikasi dummy.
abstract final class MockSocialData {
  static final DateTime now = DateTime.now();

  static final List<Event> events = <Event>[
    Event(
      id: 'e_1',
      roomId: 'r_lupus',
      roomName: 'Lupus',
      title: 'Webinar "Hidup Seimbang dengan Autoimun"',
      description:
          'Sesi bincang hangat bersama sesama penyintas mengenai menjaga ritme istirahat, manajemen stres ringan, dan membangun dukungan sekitar.',
      startAt: now.add(const Duration(days: 4, hours: 10)),
      locationName: 'Daring via Ruang Video Komunitas',
      locationUrl: 'https://immuno.demo/webinar',
      isOnline: true,
      coverLabel: 'Sampul Webinar Komunitas',
      organizerUsername: 'admin_lupus',
      attendeeUsernames: const <String>[
        'rembulan',
        'senja_tenang',
        'mentari_pagi',
        'kupu_ungu',
      ],
      totalAttendees: 28,
      isAttending: true,
    ),
    Event(
      id: 'e_2',
      roomId: 'r_lupus',
      roomName: 'Lupus',
      title: 'Kopdar Penyintas Surabaya',
      description:
          'Temu sapa santai akhir pekan di taman kota yang teduh. Terbuka untuk anggota yang ingin berkenalan langsung dengan teman senasib.',
      startAt: now.add(const Duration(days: 11, hours: 4)),
      locationName: 'Taman Bungkul, Surabaya',
      locationUrl: 'https://maps.google.com/?q=Taman+Bungkul+Surabaya',
      isOnline: false,
      coverLabel: 'Sampul Kopdar Surabaya',
      organizerUsername: 'moderator_ani',
      attendeeUsernames: const <String>[
        'rembulan',
        'ombak_kecil',
        'mentari_pagi',
      ],
      totalAttendees: 14,
      isAttending: false,
    ),
    Event(
      id: 'e_3',
      roomId: 'r_lupus',
      roomName: 'Lupus',
      title: 'Sesi Berbagi Cerita (Audio)',
      description:
          'Ruang dengar santai berdurasi 45 menit untuk berbagi cerita ringan minggu ini.',
      startAt: now.subtract(const Duration(days: 5)),
      locationName: 'Audio Komunitas',
      isOnline: true,
      coverLabel: 'Sampul Sesi Audio',
      organizerUsername: 'admin_lupus',
      attendeeUsernames: const <String>['rembulan', 'lintang'],
      totalAttendees: 19,
      isAttending: false,
    ),
  ];

  static List<Friend> buildInitialFriends(List<User> allUsers) {
    User byId(String id) => allUsers.firstWhere((User u) => u.id == id);

    return <Friend>[
      Friend(
        user: byId('u_rembulan'),
        status: FriendshipStatus.friends,
        mutualFriendCount: 1,
        sharedRoomCount: 2,
        sharedRoomNames: const <String>['Lupus', 'Curhat'],
      ),
      Friend(
        user: byId('u_senja'),
        status: FriendshipStatus.friends,
        mutualFriendCount: 1,
        sharedRoomCount: 1,
        sharedRoomNames: const <String>['Hashimoto'],
      ),
      Friend(
        user: byId('u_ombak'),
        status: FriendshipStatus.pendingIn,
        mutualFriendCount: 2,
        sharedRoomCount: 1,
        sharedRoomNames: const <String>['Lupus'],
      ),
      Friend(
        user: byId('u_fajar'),
        status: FriendshipStatus.pendingIn,
        mutualFriendCount: 0,
        sharedRoomCount: 1,
        sharedRoomNames: const <String>['Curhat'],
      ),
      Friend(
        user: byId('u_lintang'),
        status: FriendshipStatus.pendingOut,
        mutualFriendCount: 1,
        sharedRoomCount: 1,
        sharedRoomNames: const <String>['Lupus'],
      ),
      Friend(
        user: byId('u_mentari'),
        status: FriendshipStatus.none,
        mutualFriendCount: 2,
        sharedRoomCount: 2,
        sharedRoomNames: const <String>['Lupus', 'Curhat'],
      ),
    ];
  }

  static final List<Conversation> conversations = <Conversation>[
    Conversation(
      id: 'conv_1',
      peerId: 'u_rembulan',
      peerUsername: 'rembulan',
      isPeerOnline: true,
      lastMessage: 'Terima kasih banyak ya sudah mau mendengarkan.',
      lastMessageAt: now.subtract(const Duration(minutes: 14)),
      unreadCount: 2,
    ),
    Conversation(
      id: 'conv_2',
      peerId: 'u_senja',
      peerUsername: 'senja_tenang',
      isPeerOnline: false,
      lastMessage: 'Semangat juga buat tugas minggu ini!',
      lastMessageAt: now.subtract(const Duration(hours: 6)),
      unreadCount: 0,
    ),
  ];

  static final List<Message> messages = <Message>[
    Message(
      id: 'msg_1',
      conversationId: 'conv_1',
      senderId: 'u_rembulan',
      type: MessageType.text,
      content: 'Halo kupu_ungu, apa kabar hari ini?',
      createdAt: now.subtract(const Duration(hours: 2)),
      isRead: true,
    ),
    Message(
      id: 'msg_2',
      conversationId: 'conv_1',
      senderId: 'u_kupu',
      type: MessageType.text,
      content: 'Halo rembulan! Hari ini lumayan tenang, lagi istirahat sore.',
      createdAt: now.subtract(const Duration(hours: 1, minutes: 40)),
      isRead: true,
    ),
    Message(
      id: 'msg_3',
      conversationId: 'conv_1',
      senderId: 'u_rembulan',
      type: MessageType.image,
      imageLabel: 'Foto secangkir teh',
      content: 'Lagi bikin teh hangat juga nih.',
      createdAt: now.subtract(const Duration(minutes: 20)),
      isRead: false,
    ),
    Message(
      id: 'msg_4',
      conversationId: 'conv_1',
      senderId: 'u_rembulan',
      type: MessageType.text,
      content: 'Terima kasih banyak ya sudah mau mendengarkan.',
      createdAt: now.subtract(const Duration(minutes: 14)),
      isRead: false,
    ),
    Message(
      id: 'msg_5',
      conversationId: 'conv_2',
      senderId: 'u_senja',
      type: MessageType.text,
      content: 'Semangat juga buat tugas minggu ini!',
      createdAt: now.subtract(const Duration(hours: 6)),
      isRead: true,
    ),
  ];

  static final List<NotificationItem> notifications = <NotificationItem>[
    NotificationItem(
      id: 'n_1',
      type: NotificationType.reaction,
      actorId: 'u_rembulan',
      actorUsername: 'rembulan',
      message: '@rembulan mengirim Peluk ke ceritamu',
      createdAt: now.subtract(const Duration(minutes: 18)),
      isRead: false,
      postId: 'p_6',
    ),
    NotificationItem(
      id: 'n_2',
      type: NotificationType.friendRequest,
      actorId: 'u_ombak',
      actorUsername: 'ombak_kecil',
      message: '@ombak_kecil mengajakmu berteman',
      createdAt: now.subtract(const Duration(hours: 1)),
      isRead: false,
    ),
    NotificationItem(
      id: 'n_3',
      type: NotificationType.eventReminder,
      actorId: 'u_admin_lupus',
      actorUsername: 'admin_lupus',
      message: 'Pengingat: Webinar "Hidup Seimbang dengan Autoimun" segera hadir',
      createdAt: now.subtract(const Duration(hours: 3)),
      isRead: false,
      eventId: 'e_1',
      roomId: 'r_lupus',
    ),
    NotificationItem(
      id: 'n_4',
      type: NotificationType.comment,
      actorId: 'u_senja',
      actorUsername: 'senja_tenang',
      message: '@senja_tenang mengirim dukungan di ceritamu',
      createdAt: now.subtract(const Duration(days: 1)),
      isRead: true,
      postId: 'p_2',
    ),
    NotificationItem(
      id: 'n_5',
      type: NotificationType.roomPost,
      actorId: 'u_mod_ani',
      actorUsername: 'moderator_ani',
      message: 'Postingan baru di Ruang Lupus',
      createdAt: now.subtract(const Duration(days: 2)),
      isRead: true,
      roomId: 'r_lupus',
      postId: 'p_1',
    ),
  ];

  static const List<String> initialRecentSearches = <String>[
    'kelelahan',
    'Lupus',
    'rembulan',
  ];
}
