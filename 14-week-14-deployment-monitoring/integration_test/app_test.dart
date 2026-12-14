import 'package:campus_notify/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'pengguna dapat login, membuka tab Tugas, validasi input, dan menambahkan tugas',
    (tester) async {
      await app.main();
      await tester.pumpAndSettle();

      // 1. Jika berada di halaman login, masuk dengan akun demo
      if (find.text('Masuk').evaluate().isNotEmpty) {
        await tester.enterText(
          find.widgetWithText(TextField, 'Email'),
          'test@campus.ac.id',
        );
        await tester.enterText(
          find.widgetWithText(TextField, 'Kata Sandi'),
          '123456',
        );
        await tester.tap(find.text('Masuk'));
        // Tunggu proses login mock selesai dan navigasi ke HomePage
        await tester.pump(const Duration(milliseconds: 700));
        await tester.pump(const Duration(milliseconds: 300));
      }

      // 2. Navigasi ke tab Tugas melalui NavigationBar MainShell
      expect(find.byKey(const Key('nav-tasks')), findsOneWidget);
      await tester.tap(find.byKey(const Key('nav-tasks')));
      await tester.pumpAndSettle();

      expect(find.text('Daftar Tugas'), findsOneWidget);

      // 3. Cek validasi input tidak valid (kosong)
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();
      expect(find.text('Judul tugas tidak boleh kosong'), findsOneWidget);

      // 4. Tambahkan tugas valid dan pastikan muncul di daftar
      await tester.enterText(
        find.byKey(const Key('task-title-field')),
        'Baca materi',
      );
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      expect(find.text('Baca materi'), findsOneWidget);
    },
  );
}
