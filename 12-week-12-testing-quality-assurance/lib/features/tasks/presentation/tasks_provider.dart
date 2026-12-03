import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/in_memory_task_repository.dart';
import '../data/task_service.dart';
import '../domain/task_item.dart';
import '../domain/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => InMemoryTaskRepository(),
);

final taskServiceProvider = Provider<TaskService>(
  (ref) => TaskService(ref.watch(taskRepositoryProvider)),
);

final taskListProvider =
    AsyncNotifierProvider<TaskListNotifier, List<TaskItem>>(
      TaskListNotifier.new,
    );

class TaskListNotifier extends AsyncNotifier<List<TaskItem>> {
  @override
  Future<List<TaskItem>> build() async {
    return ref.watch(taskServiceProvider).loadTasks();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(taskServiceProvider).loadTasks(),
    );
  }

  Future<void> addTask(String rawTitle) async {
    final created = await ref.read(taskServiceProvider).createTask(rawTitle);
    final current = state.value ?? const <TaskItem>[];
    state = AsyncData([created, ...current]);
  }

  Future<void> toggleTask(String id) async {
    final updated = await ref.read(taskServiceProvider).toggleTask(id);
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.map((item) => item.id == id ? updated : item).toList(),
    );
  }
}
