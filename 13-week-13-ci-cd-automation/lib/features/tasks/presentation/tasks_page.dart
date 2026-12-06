import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/task_item.dart';
import '../domain/task_validator.dart';
import 'tasks_provider.dart';

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  final TextEditingController _controller = TextEditingController();
  String? _validationError;
  bool _isSaving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final raw = _controller.text;
    final error = validateTaskTitle(raw);
    if (error != null) {
      setState(() {
        _validationError = error;
      });
      return;
    }

    setState(() {
      _validationError = null;
      _isSaving = true;
    });

    try {
      await ref.read(taskListProvider.notifier).addTask(raw);
      if (!mounted) return;
      _controller.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan tugas: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(taskListProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('task-title-field'),
                    controller: _controller,
                    onChanged: (_) {
                      if (_validationError != null) {
                        setState(() => _validationError = null);
                      }
                    },
                    onSubmitted: (_) => _handleSave(),
                    decoration: InputDecoration(
                      labelText: 'Judul tugas',
                      hintText: 'Contoh: Baca materi',
                      errorText: _validationError,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    key: const Key('save-task-button'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(96, 54),
                    ),
                    onPressed: _isSaving ? null : _handleSave,
                    child: const Text('Simpan'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: tasksAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    key: Key('tasks-loading'),
                  ),
                ),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: scheme.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Terjadi kesalahan: $error',
                        key: const Key('tasks-error'),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('tasks-retry-button'),
                        onPressed: () =>
                            ref.read(taskListProvider.notifier).refresh(),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada tugas. Tambahkan tugas pertama Anda!',
                        key: Key('tasks-empty'),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return _TaskTile(
                        task: task,
                        onToggle: () => ref
                            .read(taskListProvider.notifier)
                            .toggleTask(task.id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.task,
    required this.onToggle,
  });

  final TaskItem task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: CheckboxListTile(
        value: task.isCompleted,
        onChanged: (_) => onToggle(),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
      ),
    );
  }
}
