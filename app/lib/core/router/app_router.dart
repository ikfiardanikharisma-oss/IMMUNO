import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/models.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_rooms_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/gallery/screens/gallery_screen.dart';
import '../../features/home/screens/compose_post_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/home/screens/post_detail_screen.dart';
import '../../features/home/screens/saved_posts_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../providers/session_provider.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<AsyncValue<User?>>(
      sessionProvider,
      (AsyncValue<User?>? prev, AsyncValue<User?> next) => notifyListeners(),
    );
  }
}

final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((Ref ref) {
  final _RouterRefreshNotifier refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);
  return buildAppRouter(ref: ref, refreshListenable: refreshNotifier);
});

bool _isPublicPath(String path) {
  return path == '/splash' ||
      path == '/login' ||
      path == '/daftar' ||
      path == '/lupa-sandi' ||
      path == '/gallery' ||
      path.startsWith('/info/');
}

/// Konfigurasi seluruh rute aplikasi Immuno (Bagian 3 00_MASTER_CONTEXT.md).
GoRouter buildAppRouter({
  String initialLocation = '/splash',
  Ref? ref,
  Listenable? refreshListenable,
}) {
  final GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: refreshListenable,
    redirect: ref == null
        ? null
        : (BuildContext context, GoRouterState state) {
            final AsyncValue<User?> session = ref.read(sessionProvider);
            final String loc = state.matchedLocation;
            final bool isPublic = _isPublicPath(loc);

            if (session.isLoading && !session.hasValue) {
              return isPublic ? null : '/splash';
            }

            final User? user = session.value;
            if (user == null) {
              return isPublic ? null : '/login';
            }

            if (loc == '/login' || loc == '/lupa-sandi') {
              return '/beranda';
            }
            return null;
          },
  routes: <RouteBase>[
    GoRoute(
      path: '/gallery',
      builder: (BuildContext context, GoRouterState state) =>
          const GalleryScreen(),
    ),
    GoRoute(
      path: '/splash',
      builder: (BuildContext context, GoRouterState state) =>
          const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (BuildContext context, GoRouterState state) =>
          const LoginScreen(),
    ),
    GoRoute(
      path: '/lupa-sandi',
      builder: (BuildContext context, GoRouterState state) =>
          const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/daftar',
      builder: (BuildContext context, GoRouterState state) =>
          const RegisterScreen(),
    ),
    GoRoute(
      path: '/onboarding/ruang',
      builder: (BuildContext context, GoRouterState state) =>
          const OnboardingRoomsScreen(),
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
                  const HomeScreen(),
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
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const SearchScreen(),
    ),
    GoRoute(
      path: '/notifikasi',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Notifikasi',
            description: 'Daftar notifikasi akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/pesan',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Pesan',
            description: 'Daftar percakapan akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/chat/:conversationId',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Chat',
            description:
                'Ruang obrolan (${state.pathParameters['conversationId']}) akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/tulis',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const ComposePostScreen(),
    ),
    GoRoute(
      path: '/post/:id',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) => PostDetailScreen(
        postId: state.pathParameters['id'] ?? '',
      ),
    ),
    GoRoute(
      path: '/ruang/:id',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Halaman Ruang',
            description:
                'Detail ruang (${state.pathParameters['id']}) akan dibangun pada Checkpoint 4.',
          ),
    ),
    GoRoute(
      path: '/event/:id',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Detail Event',
            description:
                'Detail event (${state.pathParameters['id']}) akan dibangun pada Checkpoint 4.',
          ),
    ),
    GoRoute(
      path: '/pengguna/:id',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Profil Anggota',
            description:
                'Profil orang lain (${state.pathParameters['id']}) akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/profil/edit',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Edit Profil',
            description: 'Ubah profil akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/tersimpan',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const SavedPostsScreen(),
    ),
    GoRoute(
      path: '/pengaturan',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Pengaturan',
            description: 'Pengaturan aplikasi akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/pengaturan/privasi',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Privasi & Keamanan',
            description: 'Pengaturan privasi akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/pengaturan/blokir',
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          const PlaceholderScreen(
            title: 'Akun Diblokir',
            description: 'Daftar akun diblokir akan dibangun pada Checkpoint 5.',
          ),
    ),
    GoRoute(
      path: '/laporkan',
      parentNavigatorKey: rootKey,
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
      parentNavigatorKey: rootKey,
      builder: (BuildContext context, GoRouterState state) =>
          PlaceholderScreen(
            title: 'Informasi',
            description:
                'Halaman info (${state.pathParameters['slug']}) akan dibangun pada Checkpoint 5.',
          ),
    ),
  ],
  );
}
