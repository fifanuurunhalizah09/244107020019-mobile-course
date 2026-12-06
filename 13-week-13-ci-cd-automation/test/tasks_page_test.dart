import 'dart:async';

import 'package:campus_notify/features/tasks/domain/task_item.dart';
import 'package:campus_notify/features/tasks/domain/task_repository.dart';
import 'package:campus_notify/features/tasks/presentation/tasks_page.dart';
import 'package:campus_notify/features/tasks/presentation/tasks_provider.dart';
import 'package:campus_notify/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _WidgetFakeTaskRepository implements TaskRepository {
  _WidgetFakeTaskRepository({
    List<TaskItem> initialTasks = const [],
    this.error,
    this.pendingLoad,
  }) : _tasks = List<TaskItem>.from(initialTasks);

  final List<TaskItem> _tasks;
  Exception? error;
  Completer<List<TaskItem>>? pendingLoad;

  @override
  Future<List<TaskItem>> getTasks() async {
    if (pendingLoad != null) {
      return pendingLoad!.future;
    }
    if (error != null) throw error!;
    return List.unmodifiable(_tasks);
  }

  @override
  Future<TaskItem> addTask(String title) async {
    if (error != null) throw error!;
    final item = TaskItem(
      id: 'w-${_tasks.length + 1}',
      title: title,
      createdAt: DateTime(2026, 12, 3),
    );
    _tasks.insert(0, item);
    return item;
  }

  @override
  Future<TaskItem> toggleTask(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    final updated = _tasks[idx].copyWith(isCompleted: !_tasks[idx].isCompleted);
    _tasks[idx] = updated;
    return updated;
  }
}

Widget _buildTestableTasksPage(TaskRepository repository) {
  return ProviderScope(
    overrides: [taskRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(theme: AppTheme.light(), home: const TasksPage()),
  );
}

void main() {
  group('TasksPage Widget Test', () {
    testWidgets('menampilkan indikator loading lalu daftar tugas', (
      tester,
    ) async {
      // Arrange: gunakan Completer agar loading dapat diuji tanpa Future.delayed
      final completer = Completer<List<TaskItem>>();
      final repo = _WidgetFakeTaskRepository(pendingLoad: completer);

      // Act
      await tester.pumpWidget(_buildTestableTasksPage(repo));
      await tester.pump();

      // Assert loading tampil sebelum future selesai
      expect(find.byKey(const Key('tasks-loading')), findsOneWidget);

      // Selesaikan future
      completer.complete([
        TaskItem(
          id: '1',
          title: 'Siapkan presentasi',
          createdAt: DateTime(2026, 12, 3),
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tasks-loading')), findsNothing);
      expect(find.text('Daftar Tugas'), findsOneWidget);
      expect(find.text('Siapkan presentasi'), findsOneWidget);
    });

    testWidgets('menampilkan empty state saat daftar tugas kosong', (
      tester,
    ) async {
      final repo = _WidgetFakeTaskRepository(initialTasks: const []);

      await tester.pumpWidget(_buildTestableTasksPage(repo));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tasks-empty')), findsOneWidget);
      expect(
        find.text('Belum ada tugas. Tambahkan tugas pertama Anda!'),
        findsOneWidget,
      );
    });

    testWidgets(
      'menampilkan pesan validasi saat input kosong atau terlalu pendek',
      (tester) async {
        final repo = _WidgetFakeTaskRepository(initialTasks: const []);

        await tester.pumpWidget(_buildTestableTasksPage(repo));
        await tester.pumpAndSettle();

        // Ketuk simpan saat input masih kosong
        await tester.tap(find.byKey(const Key('save-task-button')));
        await tester.pumpAndSettle();

        expect(find.text('Judul tugas tidak boleh kosong'), findsOneWidget);
        expect(find.byKey(const Key('tasks-empty')), findsOneWidget);

        // Kasus regresi: input hanya spasi atau kurang dari 3 huruf
        await tester.enterText(find.byKey(const Key('task-title-field')), 'ab');
        await tester.tap(find.byKey(const Key('save-task-button')));
        await tester.pumpAndSettle();

        expect(find.text('Judul tugas minimal 3 karakter'), findsOneWidget);
      },
    );

    testWidgets('menambahkan tugas baru dan menampilkannya di daftar', (
      tester,
    ) async {
      final repo = _WidgetFakeTaskRepository(initialTasks: const []);

      await tester.pumpWidget(_buildTestableTasksPage(repo));
      await tester.pumpAndSettle();

      // Act: masukkan teks & tekan simpan menggunakan Key sesuai modul
      await tester.enterText(
        find.byKey(const Key('task-title-field')),
        'Baca materi',
      );
      await tester.tap(find.byKey(const Key('save-task-button')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Baca materi'), findsOneWidget);
      expect(find.byKey(const Key('tasks-empty')), findsNothing);
    });

    testWidgets(
      'menampilkan error state dan dapat mencoba ulang saat gagal muat',
      (tester) async {
        final repo = _WidgetFakeTaskRepository(
          initialTasks: [
            TaskItem(
              id: '1',
              title: 'Tugas pulih',
              createdAt: DateTime(2026, 12, 3),
            ),
          ],
          error: Exception('Server gagal diakses'),
        );

        await tester.pumpWidget(_buildTestableTasksPage(repo));
        await tester.pumpAndSettle();

        // Assert error state tampil
        expect(find.byKey(const Key('tasks-error')), findsOneWidget);
        expect(find.byKey(const Key('tasks-retry-button')), findsOneWidget);

        // Pulihkan error lalu tekan Coba lagi
        repo.error = null;
        await tester.tap(find.byKey(const Key('tasks-retry-button')));
        await tester.pumpAndSettle();

        expect(find.text('Tugas pulih'), findsOneWidget);
      },
    );

    testWidgets(
      'menandai tugas sebagai selesai saat CheckboxListTile ditekan',
      (tester) async {
        final repo = _WidgetFakeTaskRepository(
          initialTasks: [
            TaskItem(
              id: '1',
              title: 'Uji widget checkbox',
              createdAt: DateTime(2026, 12, 3),
            ),
          ],
        );

        await tester.pumpWidget(_buildTestableTasksPage(repo));
        await tester.pumpAndSettle();

        final checkboxBefore = tester.widget<CheckboxListTile>(
          find.byType(CheckboxListTile),
        );
        expect(checkboxBefore.value, isFalse);

        await tester.tap(find.byType(CheckboxListTile));
        await tester.pumpAndSettle();

        final checkboxAfter = tester.widget<CheckboxListTile>(
          find.byType(CheckboxListTile),
        );
        expect(checkboxAfter.value, isTrue);
      },
    );
  });
}
