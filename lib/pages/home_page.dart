import 'package:flutter/material.dart';
import '../models/task_model.dart';
import 'category_page.dart';

class HomePage extends StatefulWidget {
  final List<TaskModel> tasks;
  final Function(String) onSearchChanged;

  const HomePage({
    Key? key,
    required this.tasks,
    required this.onSearchChanged,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  bool _showCompleted = false;
  bool _showPending = false;

  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      widget.onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchTaskAndGo(String query) {
    final q = query.trim();
    if (q.isEmpty && _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan kata kunci atau pilih kategori')),
      );
      return;
    }

    final matches = widget.tasks.where((t) {
      final titleMatch = q.isEmpty ? true : t.title.toLowerCase().contains(q.toLowerCase());
      final categoryMatch = _selectedCategory == null ? true : t.category == _selectedCategory;
      return titleMatch && categoryMatch;
    }).toList();

    if (matches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas tidak ditemukan')),
      );
      return;
    }

    final targetCategory = matches.first.category;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryPage(
          categoryKey: targetCategory,
          tasks: widget.tasks,
          onToggle: (task) {
            setState(() {
              task.isDone = !task.isDone;
            });
          },
          onEdit: (task) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Edit task belum diimplementasi')),
            );
          },
          onDelete: (task) {
            setState(() {
              widget.tasks.remove(task);
            });
          },
        ),
      ),
    );
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final textColor = isDark ? Colors.white : Colors.black;
        return SafeArea(
          child: Container(
            color: isDark ? const Color(0xFF222222) : Colors.white,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'Pilih Kategori Filter',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: textColor,
                    ),
                  ),
                ),
                _buildFilterOption('education', 'Pendidikan', Colors.blue),
                _buildFilterOption('work', 'Pekerjaan', Colors.red),
                _buildFilterOption('personal', 'Pribadi', Colors.orange),
                _buildFilterOption('health', 'Kesehatan', Colors.purple),
                ListTile(
                  leading: const Icon(Icons.clear, color: Colors.grey),
                  title: Text('Hapus Filter', style: TextStyle(color: textColor)),
                  onTap: () {
                    setState(() => _selectedCategory = null);
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterOption(String key, String label, Color color) {
    return ListTile(
      leading: Icon(Icons.label, color: color),
      title: Text(label),
      trailing: _selectedCategory == key ? const Icon(Icons.check, color: Colors.green) : null,
      onTap: () {
        setState(() => _selectedCategory = key);
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : Colors.grey.shade100;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey.shade400 : Colors.grey;
    final headerColor = const Color(0xFF4CAF50);

    final doneTasks = widget.tasks.where((t) => t.isDone).toList();
    final pendingTasks = widget.tasks.where((t) => !t.isDone).toList();

    String _selectedCategoryLabel() {
      switch (_selectedCategory) {
        case 'education':
          return 'Pendidikan';
        case 'work':
          return 'Pekerjaan';
        case 'personal':
          return 'Pribadi';
        case 'health':
          return 'Kesehatan';
        default:
          return '';
      }
    }

    return SafeArea(
      child: Scaffold(
        backgroundColor: bgColor,
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 70, left: 20, right: 20, bottom: 30),
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "Welcome",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (value) => _searchTaskAndGo(value),
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: _selectedCategory == null
                            ? "Cari tugas"
                            : "Cari tugas di kategori: ${_selectedCategoryLabel()}",
                        hintStyle: TextStyle(color: subTextColor),
                        prefixIcon: Icon(Icons.search, color: subTextColor),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.filter_list, color: subTextColor),
                          onPressed: _showFilterOptions,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "All Progress",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
                    ),
                    const SizedBox(height: 12),

                    GestureDetector(
                      onTap: () => setState(() => _showCompleted = !_showCompleted),
                      child: _buildProgressCard(
                        color: Colors.blue,
                        icon: Icons.check_circle,
                        count: doneTasks.length,
                        title: "Complete",
                        expanded: _showCompleted,
                        tasks: doneTasks,
                        cardColor: cardColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                      ),
                    ),
                    const SizedBox(height: 12),

                    GestureDetector(
                      onTap: () => setState(() => _showPending = !_showPending),
                      child: _buildProgressCard(
                        color: Colors.red,
                        icon: Icons.cancel,
                        count: pendingTasks.length,
                        title: "Pending",
                        expanded: _showPending,
                        tasks: pendingTasks,
                        cardColor: cardColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard({
    required Color color,
    required IconData icon,
    required int count,
    required String title,
    bool expanded = false,
    required List<TaskModel> tasks,
    required Color cardColor,
    required Color textColor,
    required Color subTextColor,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withOpacity(0.15),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("$count",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
                    Text(title, style: TextStyle(fontSize: 14, color: subTextColor)),
                  ],
                ),
              ),
              Icon(
                expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: subTextColor,
              ),
            ],
          ),
          if (expanded && tasks.isNotEmpty) ...[
            const SizedBox(height: 12),
            Column(
              children: tasks.map((t) {
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: cardColor.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: t.isDone ? Colors.green.withOpacity(0.4) : Colors.grey.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        t.isDone ? Icons.check_circle : Icons.circle_outlined,
                        color: t.isDone ? Colors.green : subTextColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          t.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: t.isDone ? Colors.green.shade400 : textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
          if (expanded && tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text('Tidak ada tugas', style: TextStyle(color: subTextColor)),
            ),
        ],
      ),
    );
  }
}
