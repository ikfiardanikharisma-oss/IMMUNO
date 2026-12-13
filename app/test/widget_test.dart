import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:immuno/core/router/app_router.dart';
import 'package:immuno/core/utils/app_date_utils.dart';
import 'package:immuno/data/mock/mock_data.dart';
import 'package:immuno/main.dart';
import 'package:immuno/providers/repository_providers.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
    AppDateUtils.ensureInitialized();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    MockSimulationConfig.simulatedDelay = Duration.zero;
    MockSimulationConfig.forceError = false;
    MockSimulationConfig.forceEmpty = false;
  });

  testWidgets('Gallery renders without overflow at 360dp width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/gallery')),
      ),
    );
    await tester.pump();

    expect(find.text('Immuno Gallery'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Splash navigates to Login when logged out', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/splash')),
      ),
    );
    await tester.pump();
    expect(find.text('Bersama, lebih kuat.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Immuno'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login rejects unknown account and succeeds for @kupu_ungu', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/login')),
      ),
    );
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'akun_lain');
    await tester.enterText(fields.at(1), 'rahasia123');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Username atau kata sandi belum cocok. Gunakan akun demo @kupu_ungu ya.',
      ),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), '@kupu_ungu');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Register -> Onboarding Pilih Ruang -> Beranda at 430dp', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/daftar')),
      ),
    );
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'bintang_pagi');
    await tester.enterText(fields.at(1), 'bintang@immuno.demo');
    await tester.enterText(fields.at(2), 'rahasia123');
    await tester.tap(find.byType(Checkbox));
    await tester.ensureVisible(find.text('Daftar'));
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Ruang yang nyaman'), findsOneWidget);
    expect(find.text('Lanjut (0 dipilih)'), findsOneWidget);

    await tester.tap(find.text('Lupus'));
    await tester.pump();
    expect(find.text('Lanjut (1 dipilih)'), findsOneWidget);

    await tester.tap(find.text('Lanjut (1 dipilih)'));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ForgotPassword renders and submits at 360dp', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(
          router: buildAppRouter(initialLocation: '/lupa-sandi'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'kupu@immuno.demo');
    await tester.tap(find.text('Kirim tautan reset'));
    await tester.pumpAndSettle();

    expect(find.text('Kirim ulang'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Beranda filters, toggles reaction, and opens PostDetail at 360dp', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/beranda')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Untukmu'), findsOneWidget);
    expect(find.text('Ruang saya'), findsOneWidget);
    expect(find.text('Lupus'), findsOneWidget);

    await tester.ensureVisible(find.text('Hashimoto'));
    await tester.tap(find.text('Hashimoto'));
    await tester.pumpAndSettle();
    expect(find.textContaining('@senja_tenang'), findsWidgets);

    await tester.ensureVisible(find.text('Untukmu'));
    await tester.tap(find.text('Untukmu'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Peluk ').first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('PostDetail DIDENGAR shows D-04 notice and submits dukungan at 360dp', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/post/p_2')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(
        'Komentar saran dinonaktifkan karena postingan ini meminta didengar.',
      ),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text(
        'Komentar saran dinonaktifkan karena postingan ini meminta didengar.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Peluk hangat untukmu!');
    await tester.tap(find.byType(InkWell).last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Peluk hangat untukmu!'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Peluk hangat untukmu!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Compose, Saved, and Search screens render cleanly at 430dp', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/tulis')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tulis Postingan'), findsOneWidget);
    expect(find.text('Saran obat dan dosis tidak diperbolehkan.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/tersimpan')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tersimpan'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [useMockApiProvider.overrideWithValue(true)],
        child: ImmunoApp(router: buildAppRouter(initialLocation: '/cari')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pencarian terakhir'), findsOneWidget);
    expect(find.text('Topik populer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
