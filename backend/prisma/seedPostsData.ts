import { CommentKind, PostKind } from '@prisma/client';

export interface SeedPostSpec {
  key: string;
  author: string;
  roomSlug: string;
  kind: PostKind;
  content: string;
  isAnonymous?: boolean;
  isPinned?: boolean;
  hoursAgo: number;
  tags: string[];
  comments: { author: string; kind: CommentKind; content: string }[];
}

export const SEED_POSTS: SeedPostSpec[] = [
  {
    key: 'p1',
    author: 'admin_lupus',
    roomSlug: 'lupus',
    kind: PostKind.DIDENGAR,
    isPinned: true,
    hoursAgo: 72,
    content:
      'Selamat datang di Ruang Lupus! Jadikan tempat ini ruang yang hangat untuk saling mendengarkan dan menghormati label postingan.',
    tags: ['#ruangaman', '#lupus'],
    comments: [
      {
        author: 'moderator_ani',
        kind: CommentKind.DUKUNGAN,
        content: 'Selamat bergabung untuk semua anggota baru di sini.',
      },
    ],
  },
  {
    key: 'p2',
    author: 'rembulan',
    roomSlug: 'lupus',
    kind: PostKind.DIDENGAR,
    hoursAgo: 2,
    content:
      'Hari ini energiku cepat habis padahal baru menyelesaikan dua hal kecil. Aku coba berdamai dengan ritmeku sendiri. #kelelahan #pelanpelan',
    tags: ['#kelelahan', '#pelanpelan'],
    comments: [
      {
        author: 'senja_tenang',
        kind: CommentKind.DUKUNGAN,
        content: 'Pelan-pelan itu tetap maju ya. Istirahatmu hari ini juga berarti.',
      },
      {
        author: 'mentari_pagi',
        kind: CommentKind.DUKUNGAN,
        content: 'Mengirim peluk hangat dari sini. Kamu tidak sendirian.',
      },
    ],
  },
  {
    key: 'p3',
    author: 'mentari_pagi',
    roomSlug: 'curhat',
    kind: PostKind.SARAN,
    hoursAgo: 4,
    content:
      'Teman-teman biasanya melakukan aktivitas ringan apa supaya sore hari tetap terasa tenang tanpa terlalu capek? #istirahat #rutinitas',
    tags: ['#istirahat', '#rutinitas'],
    comments: [
      {
        author: 'rembulan',
        kind: CommentKind.SARAN,
        content: 'Aku biasanya dengar audio buku atau musik akustik sambil rebahan.',
      },
      {
        author: 'lintang',
        kind: CommentKind.SARAN,
        content: 'Menulis tiga hal kecil yang disyukuri sering bikin hati lebih lega.',
      },
    ],
  },
  {
    key: 'p4',
    author: 'kupu_ungu',
    roomSlug: 'curhat',
    kind: PostKind.DIDENGAR,
    isAnonymous: true,
    hoursAgo: 7,
    content:
      'Hari ini butuh didengar sebentar. Menjelaskan kondisi ke orang sekitar cukup melelahkan, tapi lega punya tempat cerita di sini. #ruangaman #kelelahan',
    tags: ['#ruangaman', '#kelelahan'],
    comments: [
      {
        author: 'moderator_ani',
        kind: CommentKind.DUKUNGAN,
        content: 'Terima kasih sudah berani bercerita di sini. Kami mendengarkan.',
      },
    ],
  },
  {
    key: 'p5',
    author: 'senja_tenang',
    roomSlug: 'hashimoto',
    kind: PostKind.SARAN,
    hoursAgo: 11,
    content:
      'Buat yang kuliah atau kerja sambil menjaga energi, kalian lebih nyaman memakai daftar tugas pendek atau blok waktu? #kuliah #semangat',
    tags: ['#kuliah', '#semangat'],
    comments: [
      {
        author: 'kupu_ungu',
        kind: CommentKind.SARAN,
        content: 'Aku pakai daftar 3 prioritas saja agar tidak kewalahan.',
      },
    ],
  },
  {
    key: 'p6',
    author: 'kupu_ungu',
    roomSlug: 'lupus',
    kind: PostKind.DIDENGAR,
    hoursAgo: 27,
    content:
      'Bersyukur pagi ini bisa duduk di teras menikmati udara segar selama sepuluh menit. Langkah kecil hari ini sudah cukup. #semangat #ceritahariini',
    tags: ['#semangat', '#ceritahariini'],
    comments: [],
  },
  {
    key: 'p7',
    author: 'fajar_baru',
    roomSlug: 'rheumatoid-arthritis',
    kind: PostKind.SARAN,
    hoursAgo: 40,
    content:
      'Ada ide hobi santai yang nyaman di akhir pekan saat energi sedang terbatas? #istirahat #hobi',
    tags: ['#istirahat', '#hobi'],
    comments: [],
  },
  {
    key: 'p8',
    author: 'ombak_kecil',
    roomSlug: 'lupus',
    kind: PostKind.SARAN,
    hoursAgo: 50,
    content:
      'Bagaimana cara kalian berkomunikasi dengan teman kelompok saat butuh izin istirahat lebih awal? #kampus #ceritahariini',
    tags: ['#kampus', '#ceritahariini'],
    comments: [],
  },
  {
    key: 'p9',
    author: 'lintang',
    roomSlug: 'lupus',
    kind: PostKind.DIDENGAR,
    isAnonymous: true,
    hoursAgo: 58,
    content:
      'Kadang lelah datang tiba-tiba di awal minggu. Malam ini ingin tidur lebih cepat dan bangun dengan hati lebih ringan. #kelelahan #istirahat',
    tags: ['#kelelahan', '#istirahat'],
    comments: [],
  },
  {
    key: 'p10',
    author: 'moderator_ani',
    roomSlug: 'curhat',
    kind: PostKind.DIDENGAR,
    hoursAgo: 64,
    content:
      'Jangan lupa beri jeda lima menit untuk menarik napas pelan di sela aktivitas hari ini ya teman-teman. #ruangaman #semangat',
    tags: ['#ruangaman', '#semangat'],
    comments: [],
  },
  {
    key: 'p11',
    author: 'senja_tenang',
    roomSlug: 'hashimoto',
    kind: PostKind.DIDENGAR,
    hoursAgo: 78,
    content:
      'Akhirnya selesai satu bagian tugas meski dikerjakan per dua puluh menit. Pelan-pelan tetap berjalan. #kuliah #pelanpelan',
    tags: ['#kuliah', '#pelanpelan'],
    comments: [],
  },
  {
    key: 'p12',
    author: 'rembulan',
    roomSlug: 'curhat',
    kind: PostKind.SARAN,
    hoursAgo: 90,
    content:
      'Kalian lebih suka suara hujan atau musik instrumental untuk menenangkan pikiran sebelum tidur? #istirahat #rutinitas',
    tags: ['#istirahat', '#rutinitas'],
    comments: [],
  },
  {
    key: 'p13',
    author: 'mentari_pagi',
    roomSlug: 'lupus',
    kind: PostKind.DIDENGAR,
    hoursAgo: 103,
    content:
      'Pagi ini tanaman kecil di balkon berbunga satu. Hal sederhana yang bikin senyum seharian. #ceritahariini #semangat',
    tags: ['#ceritahariini', '#semangat'],
    comments: [],
  },
  {
    key: 'p14',
    author: 'kupu_ungu',
    roomSlug: 'hashimoto',
    kind: PostKind.SARAN,
    hoursAgo: 118,
    content:
      'Ada ide camilan sore sederhana yang mudah disiapkan di kos saat energi pas-pasan? #rutinitas #istirahat',
    tags: ['#rutinitas', '#istirahat'],
    comments: [],
  },
  {
    key: 'p15',
    author: 'langit_biru',
    roomSlug: 'tanya-pengalaman',
    kind: PostKind.SARAN,
    hoursAgo: 132,
    content:
      'Bagaimana cara kalian mengatur ulang jadwal harian saat rencana mendadak berubah? #rutinitas',
    tags: ['#rutinitas'],
    comments: [],
  },
  {
    key: 'p16',
    author: 'embun_pagi',
    roomSlug: 'lupus',
    kind: PostKind.DIDENGAR,
    hoursAgo: 1,
    content:
      'Catatan akun privat untuk teman dekat: hari ini belajar menerima batas tenaga sendiri.',
    tags: ['#pelanpelan'],
    comments: [],
  },
];
