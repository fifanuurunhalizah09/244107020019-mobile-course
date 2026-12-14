import 'package:campus_notify/features/tasks/data/task_service.dart';
import 'package:campus_notify/features/tasks/domain/task_item.dart';
import 'package:campus_notify/features/tasks/domain/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Implementasi fake terkendali untuk menguji sukses, kosong, maupun error tanpa jaringan.
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({List<TaskItem> initialTasks = const [], this.error})
    : _tasks = List<TaskItem>.from(initialTasks);

  final List<TaskItem> _tasks;
  final Exception? error;
  int addCallCount = 0;

  @override
  Future<List<TaskItem>> getTasks() async {
    if (error != null) throw error!;
    return List.unmodifiable(_tasks);
  }

  @override
  Future<TaskItem> addTask(String title) async {
    addCallCount++;
    if (error != null) throw error!;
    final task = TaskItem(
      id: 'fake-${_tasks.length + 1}',
      title: title,
      createdAt: DateTime(2026, 12, 3),
    );
    _tasks.insert(0, task);
    return task;
  }

  @override
  Future<TaskItem> toggleTask(String id) async {
    if (error != null) throw error!;
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx == -1) throw Exception('Tugas tidak ditemukan');
    final updated = _tasks[idx].copyWith(isCompleted: !_tasks[idx].isCompleted);
    _tasks[idx] = updated;
    return updated;
  }
}

void main() {
  group('TaskService dengan FakeTaskRepository', () {
    test('meneruskan daftar tugas dari repository saat sukses', () async {
      // Arrange
      final seed = [
        TaskItem(
          id: '1',
          title: 'Baca materi',
          createdAt: DateTime(2026, 12, 3),
        ),
      ];
      final service = TaskService(FakeTaskRepository(initialTasks: seed));

      // Act
      final tasks = await service.loadTasks();

      // Assert
      expect(tasks, hasLength(1));
      expect(tasks.first.title, 'Baca materi');
    });

    test('meneruskan exception saat repository gagal (tidak berubah menjadi list kosong)', () async {
      // Arrange
      final service = TaskService(
        FakeTaskRepository(error: Exception('Koneksi server terputus')),
      );

      // Act & Assert
      await expectLater(service.loadTasks(), throwsA(isA<Exception>()));
    });

    test(
      'createTask memangkas spasi tepi sebelum menyimpan ke repository',
      () async {
        // Arrange
        final fakeRepo = FakeTaskRepository();
        final service = TaskService(fakeRepo);

        // Act
        final created = await service.createTask('  Kerjakan Unit Test  ');

        // Assert
        expect(created.title, 'Kerjakan Unit Test');
        expect(fakeRepo.addCallCount, 1);
      },
    );

    test(
      'createTask menolak judul tidak valid tanpa memanggil repository',
      () async {
        // Arrange
        final fakeRepo = FakeTaskRepository();
        final service = TaskService(fakeRepo);

        // Act & Assert
        await expectLater(
          () => service.createTask('   '),
          throwsA(isA<FormatException>()),
        );
        expect(fakeRepo.addCallCount, 0);
      },
    );

    test('toggleTask mengubah status selesai tugas', () async {
      // Arrange
      final fakeRepo = FakeTaskRepository(
        initialTasks: [
          TaskItem(
            id: 't1',
            title: 'Uji regresi',
            createdAt: DateTime(2026, 12, 3),
          ),
        ],
      );
      final service = TaskService(fakeRepo);

      // Act
      final updated = await service.toggleTask('t1');

      // Assert
      expect(updated.isCompleted, isTrue);
    });
  });
}
