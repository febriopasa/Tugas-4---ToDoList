import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String category; // 'education','work','personal','health'

  @HiveField(4)
  bool isDone;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime? dueDate;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.isDone,
    required this.createdAt,
    this.dueDate,
  });

  bool get hasDueDate => dueDate != null;
}
