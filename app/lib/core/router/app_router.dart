import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/gallery/screens/gallery_screen.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

/// Konfigurasi seluruh rute aplikasi Immuno (Bagian 3 00_MASTER_CONTEXT.md).
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/gallery',
  routes: <RouteBase>[
    GoRoute(
      path: '/gallery',
      builder: (BuildContext context, GoRouterState state) =>
          const GalleryScreen(),
    ),
    GoRoute(
      path: '/splash',
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Splash',
            description: 'Layar pembuka akan dibangun pada Checkpoint 2.',
          ),
    ),
    GoRoute(
      path: '/login',
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Login',
            description: 'Layar masuk akan dibangun pada Checkpoint 2.',
          ),
    ),
    GoRoute(
      path: '/lupa-sandi',
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Lupa Kata Sandi',
            description: 'Layar reset kata sandi akan dibangun pada Checkpoint 2.',
          ),
    ),
    GoRoute(
      path: '/daftar',
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Daftar',
            description: 'Layar pendaftaran akan dibangun pada Checkpoint 2.',
          ),
    ),
    GoRoute(
      path: '/onboarding/ruang',
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Pilih Ruang',
            description: 'Layar onboarding ruang akan dibangun pada Checkpoint 2.',
          ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (
        BuildContext context,
        GoRouterState state,
        StatefulNavigationShell navigationShell,
      ) => AppShell(navigationShell: navigationShell),
      branches: <StatefulShellBranch>[
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/beranda',
              builder: (BuildContext context, GoRouterState state) =>
                  const PlaceholderScreen(
                    title: 'Immuno',
                    description: 'Feed Beranda akan dibangun pada Checkpoint 3.',
                    isShellTab: true,
                  ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/komunitas',
              builder: (BuildContext context, GoRouterState state) =>
                  const PlaceholderScreen(
                    title: 'Komunitas',
                    description:
                        'Daftar Ruang saya dan Jelajahi akan dibangun pada Checkpoint 4.',
                    isShellTab: true,
                  ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/teman',
              builder: (BuildContext context, GoRouterState state) =>
                  const PlaceholderScreen(
                    title: 'Teman',
                    description:
                        'Rekomendasi, Teman saya, dan Permintaan akan dibangun pada Checkpoint 5.',
                    isShellTab: true,
                  ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: '/profil',
              builder: (BuildContext context, GoRouterState state) =>
                  const PlaceholderScreen(
                    title: 'Profil',
                    description: 'Profil Saya akan dibangun pada Checkpoint 5.',
                    isShellTab: true,
                  ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/cari',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Cari',
            description: 'Pencarian postingan, ruang, dan orang (Checkpoint 3).',
          ),
    ),
    GoRoute(
      path: '/notifikasi',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Notifikasi',
            description: 'Daftar notifikasi akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/pesan',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Pesan',
            description: 'Daftar percakapan akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/chat/:conversationId',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Chat',
            description:
                'Ruang obrolan (${state.pathParameters['conversationId']}) akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/tulis',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Tulis Postingan',
            description: 'Form menulis cerita akan dibangun pada Checkpoint 3.',
          ),
    ),
    GoRoute(
      path: '/post/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Cerita',
            description:
                'Detail postingan (${state.pathParameters['id']}) akan dibangun pada Checkpoint 3.',
          ),
    ),
    GoRoute(
      path: '/ruang/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Halaman Ruang',
            description:
                'Detail ruang (${state.pathParameters['id']}) akan dibangun pada Checkpoint 4.',
          ),
    ),
    GoRoute(
      path: '/event/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Detail Event',
            description:
                'Detail event (${state.pathParameters['id']}) akan dibangun pada Checkpoint 4.',
          ),
    ),
    GoRoute(
      path: '/pengguna/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Profil Anggota',
            description:
                'Profil orang lain (${state.pathParameters['id']}) akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/profil/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Edit Profil',
            description: 'Ubah profil akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/tersimpan',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Tersimpan',
            description: 'Daftar postingan tersimpan (Checkpoint 3).',
          ),
    ),
    GoRoute(
      path: '/pengaturan',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Pengaturan',
            description: 'Pengaturan aplikasi akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/pengaturan/privasi',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Privasi & Keamanan',
            description: 'Pengaturan privasi akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/pengaturan/blokir',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Akun Diblokir',
            description: 'Daftar akun diblokir akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/laporkan',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        final String targetType = state.uri.queryParameters['type'] ?? 'POST';
        final String targetId = state.uri.queryParameters['id'] ?? '-';
        return PlaceholderScreen(
          title: 'Laporkan',
          description:
              'Form laporan ($targetType: $targetId) akan dibangun pada Checkpoint 5.',
        );
      },
    ),
    GoRoute(
      path: '/info/:slug',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Informasi',
            description:
                'Halaman info (${state.pathParameters['slug']}) akan dibangun pada Checkpoint 5.',
          ),
    ),
  ],
);
