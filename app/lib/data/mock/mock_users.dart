import '../../core/utils/app_exception.dart';
import '../models/models.dart';

/// Flag simulasi untuk demo state (loading 300-600 ms, kosong, galat).
class MockSimulationConfig {
  static Duration simulatedDelay = const Duration(milliseconds: 420);
  static bool forceError = false;
  static bool forceEmpty = false;
}

Future<void> simulateMockNetwork() async {
  await Future<void>.delayed(MockSimulationConfig.simulatedDelay);
  if (MockSimulationConfig.forceError) {
    throw const AppException('Koneksi bermasalah. Coba lagi ya.');
  }
}

/// Data pengguna fiktif sesuai Bagian 8 Master Context.
abstract final class MockUsersData {
  static const User demoUser = User(
    id: 'u_kupu',
    email: 'kupu_ungu@immuno.demo',
    username: 'kupu_ungu',
    bio: 'Menjalani hari dengan tenang bersama teman-teman senasib.',
    city: 'Surabaya',
    ageRange: '20-25 th',
    conditions: <String>['Lupus'],
    showCondition: false,
    showCity: false,
    isPrivate: false,
    postCount: 4,
    friendCount: 2,
    supportCount: 28,
    joinedRoomIds: <String>['r_lupus', 'r_hashimoto', 'r_curhat'],
  );

  static const List<User> otherUsers = <User>[
    User(
      id: 'u_rembulan',
      email: 'rembulan@immuno.demo',
      username: 'rembulan',
      bio: 'Suka menulis jurnal harian dan menyeduh teh hangat sore hari.',
      city: 'Surabaya',
      ageRange: '20-25 th',
      conditions: <String>['Lupus'],
      showCondition: true,
      showCity: true,
      postCount: 6,
      friendCount: 8,
      supportCount: 41,
      joinedRoomIds: <String>['r_lupus', 'r_curhat', 'r_event'],
    ),
    User(
      id: 'u_senja',
      email: 'senja_tenang@immuno.demo',
      username: 'senja_tenang',
      bio: 'Pelan-pelan itu tetap maju. Mahasiswa tingkat akhir.',
      city: 'Bandung',
      ageRange: '20-25 th',
      conditions: <String>['Hashimoto'],
      showCondition: true,
      showCity: true,
      postCount: 5,
      friendCount: 6,
      supportCount: 33,
      joinedRoomIds: <String>['r_hashimoto', 'r_kuliah'],
    ),
    User(
      id: 'u_ombak',
      email: 'ombak_kecil@immuno.demo',
      username: 'ombak_kecil',
      bio: 'Belajar mendengarkan sinyal tubuh saat jadwal padat.',
      city: 'Surabaya',
      ageRange: '26-30 th',
      conditions: <String>['Lupus'],
      showCondition: true,
      showCity: true,
      postCount: 3,
      friendCount: 4,
      supportCount: 19,
      joinedRoomIds: <String>['r_lupus', 'r_tanya'],
    ),
    User(
      id: 'u_fajar',
      email: 'fajar_baru@immuno.demo',
      username: 'fajar_baru',
      bio: 'Mencari ritme kerja yang ramah energi setiap pagi.',
      city: 'Yogyakarta',
      ageRange: '26-30 th',
      conditions: <String>['RA'],
      showCondition: true,
      showCity: true,
      postCount: 2,
      friendCount: 5,
      supportCount: 14,
      joinedRoomIds: <String>['r_ra', 'r_curhat'],
    ),
    User(
      id: 'u_lintang',
      email: 'lintang@immuno.demo',
      username: 'lintang',
      bio: 'Senang berbagi tips mengatur waktu istirahat.',
      city: 'Malang',
      ageRange: '20-25 th',
      conditions: <String>['Lupus'],
      showCondition: true,
      showCity: true,
      postCount: 4,
      friendCount: 7,
      supportCount: 25,
      joinedRoomIds: <String>['r_lupus', 'r_kuliah'],
    ),
    User(
      id: 'u_mentari',
      email: 'mentari_pagi@immuno.demo',
      username: 'mentari_pagi',
      bio: 'Suka berkebun kecil di balkon saat akhir pekan.',
      city: 'Surabaya',
      ageRange: '20-25 th',
      conditions: <String>['Lupus', 'Psoriasis'],
      showCondition: true,
      showCity: true,
      postCount: 7,
      friendCount: 9,
      supportCount: 52,
      joinedRoomIds: <String>['r_lupus', 'r_psoriasis', 'r_curhat'],
    ),
    User(
      id: 'u_admin_lupus',
      email: 'admin_lupus@immuno.demo',
      username: 'admin_lupus',
      bio: 'Pengelola Ruang Lupus. Menjaga ruang tetap hangat dan aman.',
      city: 'Jakarta',
      conditions: <String>['Lupus'],
      showCondition: true,
      postCount: 12,
      friendCount: 20,
      supportCount: 110,
      joinedRoomIds: <String>['r_lupus', 'r_event'],
    ),
    User(
      id: 'u_mod_ani',
      email: 'moderator_ani@immuno.demo',
      username: 'moderator_ani',
      bio: 'Moderator komunitas yang siap membantu anggota baru.',
      city: 'Semarang',
      conditions: <String>['Lupus'],
      showCondition: true,
      postCount: 8,
      friendCount: 15,
      supportCount: 78,
      joinedRoomIds: <String>['r_lupus', 'r_curhat'],
    ),
    User(
      id: 'u_embun',
      email: 'embun_pagi@immuno.demo',
      username: 'embun_pagi',
      bio: 'Akun privat untuk berbagi hanya dengan teman dekat.',
      city: 'Solo',
      conditions: <String>['Lupus'],
      isPrivate: true,
      postCount: 2,
      friendCount: 1,
      supportCount: 9,
      joinedRoomIds: <String>['r_lupus'],
    ),
  ];
}
