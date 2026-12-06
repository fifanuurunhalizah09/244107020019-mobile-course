import '../domain/task_item.dart';
import '../domain/task_repository.dart';

/// Implementasi penyimpanan tugas di memori untuk menjalankan aplikasi secara lokal.
class InMemoryTaskRepository implements TaskRepository {
  InMemoryTaskRepository({List<TaskItem>? initialTasks})
      : _tasks = List<TaskItem>.from(
          initialTasks ??
              [
                TaskItem(
                  id: 'task-1',
                  title: 'Review materi Clean Architecture',
                  createdAt: DateTime(2026, 12, 1, 9, 0),
                ),
                TaskItem(
                  id: 'task-2',
                  title: 'Kumpulkan tugas Praktikum Minggu 12',
                  isCompleted: true,
                  createdAt: DateTime(2026, 12, 2, 14, 30),
                ),
              ],
        );

  final List<TaskItem> _tasks;
  int _counter = 100;

  @override
  Future<List<TaskItem>> getTasks() async {
    return List.unmodifiable(_tasks);
  }

  @override
  Future<TaskItem> addTask(String title) async {
    _counter++;
    final item = TaskItem(
      id: 'task-$_counter',
      title: title,
      createdAt: DateTime.now(),
    );
    _tasks.insert(0, item);
    return item;
  }

  @override
  Future<TaskItem> toggleTask(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) {
      throw StateError('Tugas dengan id $id tidak ditemukan');
    }
    final updated = _tasks[index].copyWith(isCompleted: !_tasks[index].isCompleted);
    _tasks[index] = updated;
    return updated;
  }
}
