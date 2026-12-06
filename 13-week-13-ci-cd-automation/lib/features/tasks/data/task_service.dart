import '../domain/task_item.dart';
import '../domain/task_repository.dart';
import '../domain/task_validator.dart';

/// Layanan bisnis untuk fitur Daftar Tugas yang bergantung pada kontrak [TaskRepository].
class TaskService {
  TaskService(this._repository);

  final TaskRepository _repository;

  /// Mengambil daftar tugas dari repository. Error diteruskan ke pemanggil.
  Future<List<TaskItem>> loadTasks() {
    return _repository.getTasks();
  }

  /// Memvalidasi judul dan menyimpan tugas baru dengan judul yang sudah di-trim.
  Future<TaskItem> createTask(String rawTitle) {
    final validationError = validateTaskTitle(rawTitle);
    if (validationError != null) {
      throw FormatException(validationError);
    }
    return _repository.addTask(rawTitle.trim());
  }

  /// Mengubah status selesai/belum selesai dari sebuah tugas.
  Future<TaskItem> toggleTask(String id) {
    if (id.trim().isEmpty) {
      throw const FormatException('ID tugas tidak valid');
    }
    return _repository.toggleTask(id);
  }
}
