import 'package:hive/hive.dart';

part 'memory_model.g.dart';

@HiveType(typeId: 0)
enum MemoryType {
  @HiveField(0)
  voice,
  @HiveField(1)
  text,
  @HiveField(2)
  photo,
  @HiveField(3)
  task,
}

@HiveType(typeId: 1)
class MemoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  String content;

  @HiveField(3)
  MemoryType type;

  @HiveField(4)
  String? linkedTaskId;

  @HiveField(5)
  String? mood;

  @HiveField(6)
  String? audioPath; // مسیر فایل صوتی

  MemoryModel({
    required this.id,
    required this.date,
    required this.content,
    required this.type,
    this.linkedTaskId,
    this.mood,
    this.audioPath,
  });
}
