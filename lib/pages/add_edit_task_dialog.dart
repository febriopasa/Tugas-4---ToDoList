import 'package:flutter/material.dart';
import '../models/task_model.dart';

class AddEditTaskDialog extends StatefulWidget {
  final TaskModel? task;
  final Function(TaskModel) onSubmit;

  const AddEditTaskDialog({Key? key, this.task, required this.onSubmit})
      : super(key: key);

  @override
  State<AddEditTaskDialog> createState() => _AddEditTaskDialogState();
}

class _AddEditTaskDialogState extends State<AddEditTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleC;
  late TextEditingController _descC;
  late TextEditingController _dateC;
  String _category = 'education';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _titleC = TextEditingController(text: widget.task?.title ?? '');
    _descC = TextEditingController(text: widget.task?.description ?? '');
    _category = widget.task?.category ?? 'education';
    _selectedDate = widget.task?.createdAt ?? DateTime.now();
    _dateC = TextEditingController(
      text: _formatDate(_selectedDate),
    );
  }

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    _dateC.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.year}";
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.deepPurple,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateC.text = _formatDate(picked);
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final id = widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final t = TaskModel(
      id: id,
      title: _titleC.text.trim(),
      description: _descC.text.trim(),
      category: _category,
      isDone: widget.task?.isDone ?? false,
      createdAt: _selectedDate,
    );
    widget.onSubmit(t);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.task == null ? 'Tambah Tugas' : 'Edit Tugas'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleC,
                decoration: const InputDecoration(labelText: 'Judul'),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descC,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _category,
                items: const [
                  DropdownMenuItem(value: 'education', child: Text('Pendidikan')),
                  DropdownMenuItem(value: 'work', child: Text('Pekerjaan')),
                  DropdownMenuItem(value: 'personal', child: Text('Pribadi')),
                  DropdownMenuItem(value: 'health', child: Text('Kesehatan')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
                decoration: const InputDecoration(labelText: 'Kategori'),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _dateC,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Tanggal Tugas',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: _pickDate,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
