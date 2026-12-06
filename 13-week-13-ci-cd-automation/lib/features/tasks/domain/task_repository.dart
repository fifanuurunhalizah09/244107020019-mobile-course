import '../domain/task_item.dart';

/// Kontrak abstrak sumber data tugas agar mudah diganti dengan Fake saat pengujian.
abstract interface class TaskRepository {
  Future<List<TaskItem>> getTasks();
  Future<TaskItem> addTask(String title);
  Future<TaskItem> toggleTask(String id);
}
