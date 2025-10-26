import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/task_model.dart';
import 'pages/home_page.dart';
import 'pages/my_tasks_page.dart';
import 'pages/settings_page.dart';
import 'pages/category_page.dart';
import 'pages/add_edit_task_dialog.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  Hive.registerAdapter(TaskModelAdapter());
  await Hive.openBox<TaskModel>('tasksBox');
  await Hive.openBox('settingsBox');

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final Box settingsBox;

  @override
  void initState() {
    super.initState();
    settingsBox = Hive.box('settingsBox');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: settingsBox.listenable(),
      builder: (context, box, _) {
        final isDarkMode = box.get('isDarkMode', defaultValue: false);

        final lightTheme = ThemeData(
          primaryColor: const Color(0xFF4CAF50),
          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.green)
              .copyWith(secondary: const Color(0xFF4CAF50)),
          scaffoldBackgroundColor: Colors.white,
          brightness: Brightness.light,
          useMaterial3: true,
        );

        final darkTheme = ThemeData(
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF4CAF50),
          colorScheme: ColorScheme.fromSwatch(
            brightness: Brightness.dark,
            primarySwatch: Colors.green,
          ).copyWith(secondary: const Color(0xFF81C784)),
          scaffoldBackgroundColor: const Color(0xFF121212),
          useMaterial3: true,
        );

        return MaterialApp(
          title: 'ToDo Simple Hive',
          debugShowCheckedModeBanner: false,
          theme: isDarkMode ? darkTheme : lightTheme,
          home: const MainScreen(),
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late final Box<TaskModel> _box;
  int _currentIndex = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _box = Hive.box<TaskModel>('tasksBox');
  }

  Future<void> _addTask(TaskModel t) async {
    await _box.put(t.id, t);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Tugas ditambahkan')));
  }

  Future<void> _updateTask(TaskModel updated) async {
    await _box.put(updated.id, updated);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Tugas diperbarui')));
  }

  Future<void> _toggleDone(TaskModel t) async {
    t.isDone = !t.isDone;
    await t.save();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t.isDone ? 'Tugas selesai' : 'Tugas diubah menjadi pending'),
      ),
    );
  }

  void _openAddDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AddEditTaskDialog(
        onSubmit: (task) => _addTask(task),
      ),
    );
  }

  void _openEditDialog(TaskModel task) {
    showDialog(
      context: context,
      builder: (ctx) => AddEditTaskDialog(
        task: task,
        onSubmit: (updated) => _updateTask(updated),
      ),
    );
  }

  void _onSearchChanged(String q) {
    setState(() {
      _searchQuery = q;
    });
  }

  void _openCategory(String categoryKey) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryPage(
          categoryKey: categoryKey,
          tasks: _box.values.toList(),
          onToggle: (t) {
            _toggleDone(t);
            setState(() {});
          },
          onEdit: (t) => _openEditDialog(t),
          onDelete: (t) async {
            await t.delete();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const greenColor = Color(0xFF4CAF50);

    return ValueListenableBuilder(
      valueListenable: _box.listenable(),
      builder: (context, Box<TaskModel> box, _) {
        final allTasks = box.values.toList();

        final filteredTasks = _searchQuery.trim().isEmpty
            ? allTasks
            : allTasks
            .where((t) =>
        t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            t.description
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()))
            .toList();

        Widget body;
        switch (_currentIndex) {
          case 0:
            body = HomePage(
              tasks: filteredTasks,
              onSearchChanged: _onSearchChanged,
            );
            break;
          case 1:
            body = MyTasksPage(
              tasks: filteredTasks,
              onOpenCategory: _openCategory,
              onToggle: (t) => _toggleDone(t),
              onEdit: (t) => _openEditDialog(t),
              onDelete: (t) async {
                await t.delete();
              },
            );
            break;
          case 2:
            body = const SettingsPage();
            break;
          default:
            body = HomePage(
              tasks: filteredTasks,
              onSearchChanged: _onSearchChanged,
            );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            selectedItemColor: greenColor,
            unselectedItemColor: Colors.grey,
            showUnselectedLabels: true,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(icon: Icon(Icons.list), label: 'My Tasks'),
              BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
            ],
          ),
          floatingActionButton: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: greenColor, size: 30),
              onPressed: _openAddDialog,
            ),
          ),
        );
      },
    );
  }
}
