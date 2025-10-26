import 'package:flutter/material.dart';
import '../models/task_model.dart';

class TaskItem extends StatefulWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TaskItem({
    Key? key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<TaskItem> createState() => _TaskItemState();
}

class _TaskItemState extends State<TaskItem> {
  Color _colorByCategory() {
    switch (widget.task.category) {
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

  String _categoryLabel() {
    switch (widget.task.category) {
      case 'education':
        return 'Pendidikan';
      case 'work':
        return 'Pekerjaan';
      case 'personal':
        return 'Pribadi';
      case 'health':
        return 'Kesehatan';
      default:
        return widget.task.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryColor = _colorByCategory();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final textColor = isDark ? Colors.white : Colors.black;
    final subTextColor = isDark ? Colors.white70 : Colors.black54;
    final cardColor = isDark
        ? Colors.grey[900]
        : Colors.white;

    return Card(
      color: cardColor,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: widget.task.isDone
              ? (isDark
              ? Colors.green.withOpacity(0.25)
              : Colors.green.withOpacity(0.2))
              : categoryColor.withOpacity(isDark ? 0.25 : 0.3),
          child: Icon(
            widget.task.isDone ? Icons.check_circle : Icons.task,
            color: widget.task.isDone ? Colors.greenAccent : categoryColor,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.task.title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: widget.task.isDone
                    ? (isDark ? Colors.greenAccent : Colors.green.shade700)
                    : textColor,
              ),
            ),
            if (widget.task.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  widget.task.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: subTextColor,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          '${_categoryLabel()} • ${widget.task.createdAt.toLocal().toString().split(' ')[0]}',
          style: TextStyle(fontSize: 13, color: subTextColor),
        ),
        trailing: PopupMenuButton<String>(
          color: isDark ? Colors.grey[850] : Colors.white,
          icon: Icon(Icons.more_vert, color: subTextColor),
          onSelected: (v) {
            if (v == 'toggle') {
              widget.onToggle();
              setState(() {});
            }
            if (v == 'edit') {
              widget.onEdit();
              setState(() {});
            }
            if (v == 'delete') {
              widget.onDelete();
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'toggle',
              child: Text(
                widget.task.isDone
                    ? 'Tandai belum selesai'
                    : 'Tandai selesai',
                style: TextStyle(color: textColor),
              ),
            ),
            PopupMenuItem(
              value: 'edit',
              child: Text('Edit', style: TextStyle(color: textColor)),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Text('Hapus', style: TextStyle(color: textColor)),
            ),
          ],
        ),
      ),
    );
  }
}
