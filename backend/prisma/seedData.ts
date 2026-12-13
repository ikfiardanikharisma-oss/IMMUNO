import { ConditionType, RoomCategory } from '@prisma/client';
export { SEED_POSTS, type SeedPostSpec } from './seedPostsData';

export interface SeedUserSpec {
  username: string;
  email: string;
  city: string;
  bio: string;
  ageRange?: string;
  isPrivate?: boolean;
  conditions: ConditionType[];
}

export const SEED_USERS: SeedUserSpec[] = [
  {
    username: 'kupu_ungu',
    email: 'kupu_ungu@immuno.demo',
    city: 'Surabaya',
    bio: 'Menjalani hari dengan tenang bersama teman-teman senasib.',
    ageRange: '20-25 th',
    conditions: [ConditionType.LUPUS],
  },
  {
    username: 'mentari_pagi',
    email: 'mentari_pagi@immuno.demo',
    city: 'Surabaya',
    bio: 'Suka berkebun kecil di balkon saat akhir pekan.',
    ageRange: '20-25 th',
    conditions: [ConditionType.LUPUS, ConditionType.PSORIASIS],
  },
  {
    username: 'senja_tenang',
    email: 'senja_tenang@immuno.demo',
    city: 'Bandung',
    bio: 'Pelan-pelan itu tetap maju. Mahasiswa tingkat akhir.',
    ageRange: '20-25 th',
    conditions: [ConditionType.HASHIMOTO],
  },
  {
    username: 'rembulan',
    email: 'rembulan@immuno.demo',
    city: 'Surabaya',
    bio: 'Suka menulis jurnal harian dan menyeduh teh hangat sore hari.',
    ageRange: '20-25 th',
    conditions: [ConditionType.LUPUS],
  },
  {
    username: 'ombak_kecil',
    email: 'ombak_kecil@immuno.demo',
    city: 'Surabaya',
    bio: 'Belajar mendengarkan sinyal tubuh saat jadwal padat.',
    ageRange: '26-30 th',
    conditions: [ConditionType.LUPUS],
  },
  {
    username: 'lintang',
    email: 'lintang@immuno.demo',
    city: 'Malang',
    bio: 'Senang berbagi tips mengatur waktu istirahat.',
    ageRange: '20-25 th',
    conditions: [ConditionType.LUPUS],
  },
  {
    username: 'fajar_baru',
    email: 'fajar_baru@immuno.demo',
    city: 'Yogyakarta',
    bio: 'Mencari ritme kerja yang ramah energi setiap pagi.',
    ageRange: '26-30 th',
    conditions: [ConditionType.RA],
  },
  {
    username: 'admin_lupus',
    email: 'admin_lupus@immuno.demo',
    city: 'Jakarta',
    bio: 'Pengelola Ruang Lupus. Menjaga ruang tetap hangat dan aman.',
    conditions: [ConditionType.LUPUS],
  },
  {
    username: 'moderator_ani',
    email: 'moderator_ani@immuno.demo',
    city: 'Semarang',
    bio: 'Moderator komunitas yang siap membantu anggota baru.',
    conditions: [ConditionType.LUPUS],
  },
  {
    username: 'embun_pagi',
    email: 'embun_pagi@immuno.demo',
    city: 'Solo',
    bio: 'Akun privat untuk berbagi hanya dengan teman dekat.',
    isPrivate: true,
    conditions: [ConditionType.LUPUS],
  },
  {
    username: 'langit_biru',
    email: 'langit_biru@immuno.demo',
    city: 'Semarang',
    bio: 'Menikmati buku ringan dan catatan rasa syukur harian.',
    conditions: [ConditionType.LAINNYA],
  },
];

export const SEED_ROOMS: {
  name: string;
  slug: string;
  description: string;
  category: RoomCategory;
}[] = [
  {
    name: 'Lupus',
    slug: 'lupus',
    description: 'Ruang berbagi cerita keseharian bagi penyintas Lupus.',
    category: RoomCategory.KONDISI,
  },
  {
    name: 'Hashimoto',
    slug: 'hashimoto',
    description: 'Berbagi ritme harian, istirahat, dan semangat bersama.',
    category: RoomCategory.KONDISI,
  },
  {
    name: 'Curhat',
    slug: 'curhat',
    description: 'Ruang aman untuk didengar ketika hari terasa berat.',
    category: RoomCategory.MENTAL,
  },
  {
    name: 'Rheumatoid Arthritis',
    slug: 'rheumatoid-arthritis',
    description: 'Berbagi tips aktivitas nyaman di rumah maupun tempat kerja.',
    category: RoomCategory.KONDISI,
  },
  {
    name: 'Psoriasis',
    slug: 'psoriasis',
    description: 'Saling menguatkan dan berbagi kebiasaan merawat diri.',
    category: RoomCategory.KONDISI,
  },
  {
    name: 'Event & Kopdar',
    slug: 'event-kopdar',
    description: 'Info diskusi daring dan temu sapa santai antar anggota.',
    category: RoomCategory.GAYA_HIDUP,
  },
  {
    name: 'Nutrisi & Resep Sehat',
    slug: 'nutrisi-resep-sehat',
    description: 'Inspirasi masakan rumahan sederhana dan nyaman di perut.',
    category: RoomCategory.GAYA_HIDUP,
  },
  {
    name: 'Kuliah Sambil Sakit',
    slug: 'kuliah-sambil-sakit',
    description: 'Berbagi strategi mengatur jadwal kuliah, tugas, dan istirahat.',
    category: RoomCategory.KAMPUS_KERJA,
  },
  {
    name: 'Sjögren',
    slug: 'sjogren',
    description: 'Komunitas berbagi cerita dan pengalaman penyintas Sjögren.',
    category: RoomCategory.KONDISI,
  },
  {
    name: 'Tanya Pengalaman',
    slug: 'tanya-pengalaman',
    description: 'Tukar pengalaman seputar adaptasi rutinitas sehari-hari.',
    category: RoomCategory.GAYA_HIDUP,
  },
];

export const LUPUS_RULES = [
  {
    order: 1,
    title: 'Saling menghormati',
    body: 'Dengarkan cerita anggota lain dengan empati tanpa menghakimi.',
  },
  {
    order: 2,
    title: 'Tanpa saran obat & dosis',
    body: 'Jangan memberi saran obat, dosis, atau menggantikan tenaga medis.',
  },
  {
    order: 3,
    title: 'Hormati label postingan',
    body: 'Pada postingan Butuh Didengar, cukup beri dukungan dan peluk.',
  },
  {
    order: 4,
    title: 'Jaga privasi',
    body: 'Jangan menyebarkan cerita atau tangkapan layar ke luar aplikasi.',
  },
  {
    order: 5,
    title: 'Beri peringatan konten sensitif',
    body: 'Tuliskan catatan di awal jika cerita membahas topik yang berat.',
  },
];
