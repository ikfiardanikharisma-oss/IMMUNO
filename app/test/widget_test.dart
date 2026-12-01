import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:immuno/core/utils/app_date_utils.dart';
import 'package:immuno/main.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
    AppDateUtils.ensureInitialized();
  });

  testWidgets('Gallery renders without overflow at 360dp width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: ImmunoApp()));
    await tester.pump();

    expect(find.text('Immuno Gallery'), findsOneWidget);
    expect(find.text('Buka Shell Bottom Nav (/beranda)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Gallery navigates to Beranda shell with 5-slot bottom nav', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: ImmunoApp()));
    await tester.pump();

    await tester.tap(find.text('Buka Shell Bottom Nav (/beranda)'));
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Komunitas'), findsOneWidget);
    expect(find.text('Teman'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
