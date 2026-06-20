import 'package:hive_flutter/hive_flutter.dart';
import '../models/memory_model.dart';
import '../models/task_model.dart';

class DatabaseService {
  static const _memoriesBox = 'memories';
  static const _tasksBox = 'tasks';

  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();
  DatabaseService._();

  // ── Init ────────────────────────────────────────────────────────────────────

  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(MemoryTypeAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(MemoryModelAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(TaskModelAdapter());

    await Hive.openBox<MemoryModel>(_memoriesBox);
    await Hive.openBox<TaskModel>(_tasksBox);

    // داده نمونه برای اولین اجرا
    await _seedIfEmpty();
  }

  Future<void> _seedIfEmpty() async {
    final box = Hive.box<MemoryModel>(_memoriesBox);
    if (box.isNotEmpty) return;

    final now = DateTime.now();
    final seeds = [
      MemoryModel(
        id: 'm1',
        date: now.subtract(const Duration(days: 2)),
        content: 'جلسه با تیم طراحی خیلی خوب پیش رفت. ایده‌های جدیدی مطرح شد.',
        type: MemoryType.text,
        mood: '😊',
      ),
      MemoryModel(
        id: 'm2',
        date: now.subtract(const Duration(days: 5)),
        content: 'پروژه رو تحویل دادم. سخت بود ولی موفق شدم 💪',
        type: MemoryType.task,
        mood: '🎉',
      ),
      MemoryModel(
        id: 'm3',
        date: now.subtract(const Duration(days: 8)),
        content: 'قدم زدن در پارک. هوا عالی بود.',
        type: MemoryType.text,
        mood: '😌',
      ),
    ];
    for (final m in seeds) {
      await box.put(m.id, m);
    }

    final taskBox = Hive.box<TaskModel>(_tasksBox);
    final taskSeeds = [
      TaskModel(id: 't1', title: 'طراحی صفحه اصلی اپ', createdAt: now),
      TaskModel(id: 't2', title: 'جلسه با مشتری ساعت ۳', createdAt: now),
      TaskModel(id: 't3', title: 'خرید هفتگی', createdAt: now),
      TaskModel(
        id: 't4',
        title: 'گزارش هفتگی رو بفرست',
        isDone: true,
        createdAt: now.subtract(const Duration(days: 1)),
        completedAt: now.subtract(const Duration(hours: 3)),
        memoryNote: 'با موفقیت فرستاده شد. رئیس راضی بود!',
      ),
    ];
    for (final t in taskSeeds) {
      await taskBox.put(t.id, t);
    }
  }

  // ── Memories ─────────────────────────────────────────────────────────────────

  Box<MemoryModel> get _mBox => Hive.box<MemoryModel>(_memoriesBox);

  List<MemoryModel> getAllMemories() {
    return _mBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  List<MemoryModel> getMemoriesForDay(DateTime day) {
    return _mBox.values.where((m) =>
      m.date.year == day.year &&
      m.date.month == day.month &&
      m.date.day == day.day
    ).toList();
  }

  /// روزهایی که خاطره دارن (برای تقویم)
  Set<int> getMemoryDaysInMonth(int year, int month) {
    return _mBox.values
      .where((m) => m.date.year == year && m.date.month == month)
      .map((m) => m.date.day)
      .toSet();
  }

  /// خاطره «این روز در سال قبل»
  MemoryModel? getOnThisDay() {
    final now = DateTime.now();
    final lastYear = now.subtract(const Duration(days: 365));
    final window = _mBox.values.where((m) =>
      m.date.month == lastYear.month &&
      m.date.day == lastYear.day
    ).toList();
    return window.isEmpty ? null : window.first;
  }

  Future<void> addMemory(MemoryModel memory) async {
    await _mBox.put(memory.id, memory);
  }

  Future<void> deleteMemory(String id) async {
    await _mBox.delete(id);
  }

  // ── Tasks ─────────────────────────────────────────────────────────────────────

  Box<TaskModel> get _tBox => Hive.box<TaskModel>(_tasksBox);

  List<TaskModel> getAllTasks() {
    return _tBox.values.toList()
      ..sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        return b.createdAt.compareTo(a.createdAt);
      });
  }

  Future<void> addTask(TaskModel task) async {
    await _tBox.put(task.id, task);
  }

  Future<void> updateTask(TaskModel task) async {
    await task.save();
  }

  Future<void> deleteTask(String id) async {
    await _tBox.delete(id);
  }

  ValueListenable<Box<MemoryModel>> get memoriesListenable => _mBox.listenable();
  ValueListenable<Box<TaskModel>> get tasksListenable => _tBox.listenable();
}
