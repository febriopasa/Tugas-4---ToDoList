// lib/pages/my_tasks_page.dart
import 'package:flutter/material.dart';
import '../models/task_model.dart';

class MyTasksPage extends StatelessWidget {
  final List<TaskModel> tasks;
  final Function(String) onOpenCategory;
  final Function(TaskModel) onToggle;
  final Function(TaskModel) onEdit;
  final Function(TaskModel) onDelete;

  const MyTasksPage({
    Key? key,
    required this.tasks,
    required this.onOpenCategory,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  Map<String, Map> _buildSummary() {
    final categories = ['education', 'work', 'personal', 'health'];
    final Map<String, Map> summary = {};
    for (var c in categories) {
      final list = tasks.where((t) => t.category == c).toList();
      summary[c] = {
        'count': list.length,
        'done': list.where((t) => t.isDone).length,
      };
    }
    return summary;
  }

  MaterialColor _colorByCategory(String c) {
    switch (c) {
      case 'education':
        return Colors.blue;
      case 'work':
        return Colors.red;
      case 'personal':
        return Colors.orange;
      case 'health':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _label(String c) {
    switch (c) {
      case 'education':
        return 'Pendidikan';
      case 'work':
        return 'Pekerjaan';
      case 'personal':
        return 'Pribadi';
      case 'health':
        return 'Kesehatan';
      default:
        return c;
    }
  }

  IconData _iconByCategory(String c) {
    switch (c) {
      case 'education':
        return Icons.school;
      case 'work':
        return Icons.work;
      case 'personal':
        return Icons.home;
      case 'health':
        return Icons.favorite;
      default:
        return Icons.folder;
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = _buildSummary();
    final categories = ['education', 'work', 'personal', 'health'];

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final recentTasks = [...tasks];

    recentTasks.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kategori',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 8),

            //GRID KATEGORI
            GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 1.4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: categories.map((c) {
                final info = summary[c]!;
                final color = _colorByCategory(c);

                return GestureDetector(
                  onTap: () => onOpenCategory(c),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? color.withOpacity(0.15)
                          : color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? color.withOpacity(0.4)
                            : color.withOpacity(0.3),
                        width: 1.2,
                      ),
                      boxShadow: [
                        if (!isDark)
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 3),
                          ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(_iconByCategory(c), color: color, size: 28),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _label(c),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                isDark ? color.shade200 : color.shade700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Total: ${info['count']} • Selesai: ${info['done']}',
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? Colors.grey[300]
                                    : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            Text(
              'Tugas yang Harus Segera Dikerjakan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 8),

            //DAFTAR TUGAS
            Expanded(
              child: recentTasks.isEmpty
                  ? Center(
                child: Text(
                  'Belum ada tugas',
                  style: TextStyle(
                    color: isDark ? Colors.grey[400] : Colors.black54,
                  ),
                ),
              )
                  : ListView.builder(
                itemCount: recentTasks.length,
                itemBuilder: (context, idx) {
                  final t = recentTasks[idx];
                  final color = _colorByCategory(t.category);

                  return Card(
                    color: isDark
                        ? const Color(0xFF1E1E1E)
                        : Colors.white,
                    elevation: isDark ? 0 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isDark
                            ? Colors.grey[800]!
                            : Colors.grey.shade300,
                        width: 1,
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: color.withOpacity(0.25),
                        child: Icon(
                          _iconByCategory(t.category),
                          color: color,
                        ),
                      ),
                      title: Text(
                        t.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : Colors.black87,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (t.description.isNotEmpty)
                            Padding(
                              padding:
                              const EdgeInsets.only(top: 4.0),
                              child: Text(
                                t.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.grey[300]
                                      : Colors.black87,
                                ),
                              ),
                            ),
                          Padding(
                            padding:
                            const EdgeInsets.only(top: 4.0),
                            child: Text(
                              '${_label(t.category)} • ${t.createdAt.toLocal().toString().split(' ')[0]}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? color.shade200
                                    : color.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          t.isDone
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color: t.isDone
                              ? Colors.green
                              : (isDark
                              ? Colors.grey[500]
                              : Colors.grey),
                        ),
                        onPressed: () => onToggle(t),
                      ),
                      onTap: null,
                      onLongPress: () => onDelete(t),
                    ),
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
