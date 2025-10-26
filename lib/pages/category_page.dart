import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../widgets/task_item.dart';
import 'add_edit_task_dialog.dart';
import 'package:hive_flutter/hive_flutter.dart';

class CategoryPage extends StatefulWidget {
  final String categoryKey; // 'education','work','personal','health'
  final List<TaskModel> tasks;
  final Function(TaskModel) onToggle;
  final Function(TaskModel) onEdit;
  final Function(TaskModel) onDelete;

  const CategoryPage({
    Key? key,
    required this.categoryKey,
    required this.tasks,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late final Box<TaskModel> _box;

  @override
  void initState() {
    super.initState();
    _box = Hive.box<TaskModel>('tasksBox');
  }

  String _title() {
    switch (widget.categoryKey) {
      case 'education':
        return 'Pendidikan';
      case 'work':
        return 'Pekerjaan';
      case 'personal':
        return 'Pribadi';
      case 'health':
        return 'Kesehatan';
      default:
        return widget.categoryKey;
    }
  }

  void _confirmDelete(TaskModel task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: const Text('Apakah kamu yakin ingin menghapus tugas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await task.delete();
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil dihapus')),
      );
    }
  }

  Future<void> _editTask(TaskModel task) async {
    await showDialog(
      context: context,
      builder: (ctx) => AddEditTaskDialog(
        task: task,
        onSubmit: (updatedTask) async {
          await _box.put(updatedTask.id, updatedTask);
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tugas diperbarui')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _box.listenable(),
      builder: (context, Box<TaskModel> box, _) {
        final filteredTasks = box.values
            .where((t) => t.category == widget.categoryKey)
            .toList();

        return Scaffold(
          appBar: AppBar(title: Text(_title())),
          body: filteredTasks.isEmpty
              ? const Center(child: Text('Belum ada tugas di kategori ini.'))
              : ListView.builder(
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              return TaskItem(
                task: task,
                onToggle: () async {
                  task.isDone = !task.isDone;
                  await task.save();
                  setState(() {});
                },
                onEdit: () => _editTask(task),
                onDelete: () => _confirmDelete(task),
              );
            },
          ),
        );
      },
    );
  }
}
