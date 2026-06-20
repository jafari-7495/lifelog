import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 2)
class TaskModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  bool isDone;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime? completedAt;

  @HiveField(5)
  String? memoryNote;

  TaskModel({
    required this.id,
    required this.title,
    this.isDone = false,
    required this.createdAt,
    this.completedAt,
    this.memoryNote,
  });
}
