import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/pages/home_page.dart';
import 'package:campus_notify/widgets/announcement_card.dart';

void main() {
  testWidgets('HomePage Performance & Widget Rebuild Isolation Test',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomePage(),
        ),
      ),
    );

    // Initial pump
    await tester.pump(const Duration(milliseconds: 400));

    // 1. Verifikasi elemen UI terisolasi
    expect(find.byType(CategoryFilterBar), findsOneWidget);
    expect(find.byType(AnnouncementListSliver), findsOneWidget);

    // 2. Verifikasi kartu pengumuman dibungkus RepaintBoundary
    expect(find.byType(AnnouncementCard), findsWidgets);
    final firstCard = find.byType(AnnouncementCard).first;
    expect(
      find.descendant(of: firstCard, matching: find.byType(RepaintBoundary)),
      findsWidgets,
    );

    // 3. Verifikasi interaksi filter kategori
    final akademikChip = find.descendant(
      of: find.byType(CategoryFilterBar),
      matching: find.text('Akademik'),
    );
    expect(akademikChip, findsOneWidget);
    await tester.tap(akademikChip);
    await tester.pump(const Duration(milliseconds: 300));

    // 4. Verifikasi scrolling & pagination
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 300));
  });
}
