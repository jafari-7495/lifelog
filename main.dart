import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import 'models/memory_model.dart';
import 'models/task_model.dart';
import 'services/database_service.dart';
import 'services/audio_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  await DatabaseService.instance.init();
  await NotificationService.instance.init();

  final onThisDay = DatabaseService.instance.getOnThisDay();
  await NotificationService.instance.setupAll(onThisDayText: onThisDay?.content);

  runApp(const LifeLogApp());
}

// ── Theme ─────────────────────────────────────────────────────────────────────

class AppColors {
  static const bg = Color(0xFF0F1117);
  static const surface = Color(0xFF1A1D27);
  static const card = Color(0xFF22253A);
  static const accent = Color(0xFF7B6EF6);
  static const accentSoft = Color(0xFF3D3875);
  static const gold = Color(0xFFE8C86A);
  static const textPrimary = Color(0xFFF0EEF8);
  static const textSecondary = Color(0xFF8E8CA8);
  static const memoryGreen = Color(0xFF4ECBA0);
  static const taskBlue = Color(0xFF5BADFF);
  static const border = Color(0xFF2E3150);
  static const danger = Color(0xFFFF6B7A);
}

// ── App ───────────────────────────────────────────────────────────────────────

class LifeLogApp extends StatelessWidget {
  const LifeLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LifeLog',
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          surface: AppColors.surface,
        ),
        fontFamily: 'Vazirmatn',
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ── Home Screen ───────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(
        index: _tab,
        children: const [TimelineTab(), CalendarTab(), TodoTab()],
      ),
      bottomNavigationBar: _BottomNav(
        current: _tab,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.timeline_rounded, 'تایم‌لاین'),
      (Icons.calendar_month_rounded, 'تقویم'),
      (Icons.check_circle_outline_rounded, 'وظایف'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      padding: const EdgeInsets.only(bottom: 20, top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final selected = i == current;
          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(items[i].$1,
                      color: selected ? AppColors.accent : AppColors.textSecondary,
                      size: 22),
                  const SizedBox(height: 4),
                  Text(items[i].$2,
                      style: TextStyle(
                        color: selected ? AppColors.accent : AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                      )),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Timeline Tab ──────────────────────────────────────────────────────────────

class TimelineTab extends StatelessWidget {
  const TimelineTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder(
        valueListenable: DatabaseService.instance.memoriesListenable,
        builder: (context, box, _) {
          final memories = DatabaseService.instance.getAllMemories();
          final onThisDay = DatabaseService.instance.getOnThisDay();
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        _GlowDot(),
                        const SizedBox(width: 10),
                        const Text('LifeLog',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                                letterSpacing: -0.5)),
                        const Spacer(),
                        _IconBtn(
                          icon: Icons.add_circle_rounded,
                          color: AppColors.accent,
                          onTap: () => _showAddMemory(context),
                        ),
                      ]),
                      const SizedBox(height: 6),
                      const Text('خاطرات زندگیت رو ثبت کن',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 20),
                      if (onThisDay != null) _OnThisDayCard(memory: onThisDay),
                      if (onThisDay != null) const SizedBox(height: 24),
                      const Text('تایم‌لاین',
                          style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: memories.isEmpty
                    ? SliverToBoxAdapter(child: _EmptyState(
                        emoji: '📭',
                        message: 'هنوز خاطره‌ای ثبت نکردی',
                        sub: 'دکمه + رو بزن و شروع کن!',
                      ))
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _MemoryCard(
                            memory: memories[i],
                            onDelete: () => DatabaseService.instance.deleteMemory(memories[i].id),
                          ),
                          childCount: memories.length,
                        ),
                      ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }

  void _showAddMemory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => const _AddMemorySheet(),
    );
  }
}

// ── Add Memory Sheet ──────────────────────────────────────────────────────────

class _AddMemorySheet extends StatefulWidget {
  const _AddMemorySheet();

  @override
  State<_AddMemorySheet> createState() => _AddMemorySheetState();
}

class _AddMemorySheetState extends State<_AddMemorySheet> {
  final _ctrl = TextEditingController();
  String _mood = '😊';
  bool _isVoiceMode = false;
  bool _isRecording = false;
  String? _recordedPath;
  Duration _recordDuration = Duration.zero;

  final moods = ['😊', '😢', '🎉', '😌', '😤', '🤩', '😴', '🥰'];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    final audio = AudioService.instance;
    if (_isRecording) {
      final path = await audio.stopRecording();
      setState(() {
        _isRecording = false;
        _recordedPath = path;
      });
    } else {
      final path = await audio.startRecording();
      if (path != null) {
        setState(() => _isRecording = true);
        // تایمر مدت ضبط
        _startTimer();
      }
    }
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!_isRecording || !mounted) return false;
      setState(() => _recordDuration += const Duration(seconds: 1));
      return _isRecording;
    });
  }

  Future<void> _save() async {
    final content = _ctrl.text.trim();
    if (content.isEmpty && _recordedPath == null) return;

    final memory = MemoryModel(
      id: const Uuid().v4(),
      date: DateTime.now(),
      content: content.isEmpty ? '🎙️ یادداشت صوتی' : content,
      type: _recordedPath != null ? MemoryType.voice : MemoryType.text,
      mood: _mood,
      audioPath: _recordedPath,
    );
    await DatabaseService.instance.addMemory(memory);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24, left: 24, right: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
          )),
          const SizedBox(height: 20),
          Row(children: [
            const Text('خاطره جدید',
                style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const Spacer(),
            // سوئیچ متنی / صوتی
            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                _ModeBtn(label: '✍️ متن', selected: !_isVoiceMode,
                    onTap: () => setState(() => _isVoiceMode = false)),
                _ModeBtn(label: '🎙️ صدا', selected: _isVoiceMode,
                    onTap: () => setState(() => _isVoiceMode = true)),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          // موود
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: moods.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => setState(() => _mood = moods[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _mood == moods[i] ? AppColors.accentSoft : AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _mood == moods[i] ? AppColors.accent : Colors.transparent,
                    ),
                  ),
                  child: Text(moods[i], style: const TextStyle(fontSize: 20)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // محتوا
          if (!_isVoiceMode)
            TextField(
              controller: _ctrl,
              maxLines: 4,
              autofocus: true,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'امروز چی شد؟',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            )
          else
            _VoiceRecorder(
              isRecording: _isRecording,
              duration: _recordDuration,
              recordedPath: _recordedPath,
              onToggle: _toggleRecording,
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('ذخیره خاطره', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeBtn({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            )),
      ),
    );
  }
}

// ── Voice Recorder Widget ─────────────────────────────────────────────────────

class _VoiceRecorder extends StatelessWidget {
  final bool isRecording;
  final Duration duration;
  final String? recordedPath;
  final VoidCallback onToggle;

  const _VoiceRecorder({
    required this.isRecording,
    required this.duration,
    required this.recordedPath,
    required this.onToggle,
  });

  String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isRecording ? AppColors.danger.withOpacity(0.5) : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          if (recordedPath != null && !isRecording) ...[
            const Icon(Icons.check_circle_rounded, color: AppColors.memoryGreen, size: 40),
            const SizedBox(height: 8),
            const Text('ضبط شد!',
                style: TextStyle(color: AppColors.memoryGreen, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => AudioService.instance.playRecording(recordedPath!),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.play_arrow_rounded, color: AppColors.accent, size: 20),
                  SizedBox(width: 6),
                  Text('پخش', style: TextStyle(color: AppColors.accent, fontSize: 13)),
                ]),
              ),
            ),
          ] else ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isRecording ? AppColors.danger.withOpacity(0.15) : AppColors.accentSoft,
                border: Border.all(
                  color: isRecording ? AppColors.danger : AppColors.accent,
                  width: 2,
                ),
              ),
              child: IconButton(
                onPressed: onToggle,
                icon: Icon(
                  isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                  color: isRecording ? AppColors.danger : AppColors.accent,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isRecording ? _fmt(duration) : 'برای ضبط بزن',
              style: TextStyle(
                color: isRecording ? AppColors.danger : AppColors.textSecondary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Memory Card ───────────────────────────────────────────────────────────────

class _MemoryCard extends StatelessWidget {
  final MemoryModel memory;
  final VoidCallback onDelete;

  const _MemoryCard({required this.memory, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final dateStr = _formatDate(memory.date);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _typeColor(memory.type).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(memory.mood ?? _typeIcon(memory.type),
                    style: const TextStyle(fontSize: 16)),
              ),
            ),
            Container(width: 1, height: 60, color: AppColors.border),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Dismissible(
              key: Key(memory.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  color: AppColors.danger.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
              ),
              onDismissed: (_) => onDelete(),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _typeColor(memory.type).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(_typeLabel(memory.type),
                            style: TextStyle(
                              color: _typeColor(memory.type),
                              fontSize: 10, fontWeight: FontWeight.w600,
                            )),
                      ),
                      const Spacer(),
                      Text(dateStr,
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    ]),
                    const SizedBox(height: 10),
                    Text(memory.content,
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontSize: 14, height: 1.5)),
                    if (memory.audioPath != null) ...[
                      const SizedBox(height: 10),
                      _AudioPlayer(path: memory.audioPath!),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final diff = now.difference(d).inDays;
    if (diff == 0) return 'امروز';
    if (diff == 1) return 'دیروز';
    if (diff < 7) return '$diff روز پیش';
    return '${d.day}/${d.month}/${d.year}';
  }

  Color _typeColor(MemoryType t) {
    switch (t) {
      case MemoryType.voice: return AppColors.gold;
      case MemoryType.text: return AppColors.accent;
      case MemoryType.photo: return AppColors.memoryGreen;
      case MemoryType.task: return AppColors.taskBlue;
    }
  }

  String _typeIcon(MemoryType t) {
    switch (t) {
      case MemoryType.voice: return '🎙️';
      case MemoryType.text: return '✍️';
      case MemoryType.photo: return '📷';
      case MemoryType.task: return '✅';
    }
  }

  String _typeLabel(MemoryType t) {
    switch (t) {
      case MemoryType.voice: return 'صوتی';
      case MemoryType.text: return 'متنی';
      case MemoryType.photo: return 'عکس';
      case MemoryType.task: return 'وظیفه';
    }
  }
}

// ── Mini Audio Player ─────────────────────────────────────────────────────────

class _AudioPlayer extends StatefulWidget {
  final String path;
  const _AudioPlayer({required this.path});

  @override
  State<_AudioPlayer> createState() => _AudioPlayerState();
}

class _AudioPlayerState extends State<_AudioPlayer> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final audio = AudioService.instance;
        if (_playing) {
          await audio.stopPlaying();
          setState(() => _playing = false);
        } else {
          await audio.playRecording(widget.path);
          setState(() => _playing = true);
          audio.positionStream.listen((_) {}).cancel();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: AppColors.gold,
            size: 18,
          ),
          const SizedBox(width: 6),
          Text(
            _playing ? 'در حال پخش...' : 'پخش صدا',
            style: const TextStyle(color: AppColors.gold, fontSize: 12),
          ),
        ]),
      ),
    );
  }
}

// ── On This Day Card ──────────────────────────────────────────────────────────

class _OnThisDayCard extends StatelessWidget {
  final MemoryModel memory;
  const _OnThisDayCard({required this.memory});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2D2560), AppColors.card],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accentSoft),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(memory.mood ?? '🌟', style: const TextStyle(fontSize: 22)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('این روز، یک سال پیش',
                  style: TextStyle(
                      color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                memory.content.length > 80
                    ? '${memory.content.substring(0, 80)}...'
                    : memory.content,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Calendar Tab ──────────────────────────────────────────────────────────────

class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  DateTime _focused = DateTime.now();
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder(
        valueListenable: DatabaseService.instance.memoriesListenable,
        builder: (context, _, __) {
          final memoryDays = DatabaseService.instance
              .getMemoryDaysInMonth(_focused.year, _focused.month);
          final selectedMemories = _selected != null
              ? DatabaseService.instance.getMemoriesForDay(_selected!)
              : <MemoryModel>[];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('تقویم',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 28, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${memoryDays.length} روز با خاطره این ماه',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                    const SizedBox(height: 24),
                    _MonthHeader(
                      focused: _focused,
                      onPrev: () => setState(
                          () => _focused = DateTime(_focused.year, _focused.month - 1)),
                      onNext: () => setState(
                          () => _focused = DateTime(_focused.year, _focused.month + 1)),
                    ),
                    const SizedBox(height: 16),
                    _WeekdayLabels(),
                    const SizedBox(height: 8),
                    _CalendarGrid(
                      focused: _focused,
                      selected: _selected,
                      memoryDays: memoryDays,
                      onDayTap: (d) => setState(() => _selected = d),
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      _LegendItem(color: AppColors.accent, label: 'امروز'),
                      const SizedBox(width: 16),
                      _LegendItem(color: AppColors.memoryGreen, label: 'خاطره دارد'),
                    ]),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              if (_selected != null) ...[
                const Divider(color: AppColors.border, height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Text(
                    'خاطرات ${_selected!.day}/${_selected!.month}/${_selected!.year}',
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
                Expanded(
                  child: selectedMemories.isEmpty
                      ? _EmptyState(
                          emoji: '📭',
                          message: 'خاطره‌ای برای این روز نداری',
                          sub: 'می‌تونی از تایم‌لاین اضافه کنی',
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          children: selectedMemories
                              .map((m) => _MemoryCard(
                                    memory: m,
                                    onDelete: () => DatabaseService.instance.deleteMemory(m.id),
                                  ))
                              .toList(),
                        ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  final DateTime focused;
  final VoidCallback onPrev, onNext;
  const _MonthHeader({required this.focused, required this.onPrev, required this.onNext});

  static const months = [
    'ژانویه', 'فوریه', 'مارس', 'آوریل', 'مه', 'ژوئن',
    'جولای', 'اوت', 'سپتامبر', 'اکتبر', 'نوامبر', 'دسامبر'
  ];

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _IconBtn(icon: Icons.chevron_left_rounded, onTap: onPrev),
      const Spacer(),
      Text('${months[focused.month - 1]} ${focused.year}',
          style: const TextStyle(
              color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
      const Spacer(),
      _IconBtn(icon: Icons.chevron_right_rounded, onTap: onNext),
    ]);
  }
}

class _WeekdayLabels extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']
          .map((d) => SizedBox(
                width: 36,
                child: Center(
                  child: Text(d,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                ),
              ))
          .toList(),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  final DateTime focused;
  final DateTime? selected;
  final Set<int> memoryDays;
  final ValueChanged<DateTime> onDayTap;

  const _CalendarGrid({
    required this.focused, required this.selected,
    required this.memoryDays, required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(focused.year, focused.month);
    final firstWeekday = DateTime(focused.year, focused.month, 1).weekday % 7;
    final rows = ((firstWeekday + daysInMonth) / 7).ceil();

    return Column(
      children: List.generate(rows, (row) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (col) {
          final idx = row * 7 + col;
          final day = idx - firstWeekday + 1;
          if (day < 1 || day > daysInMonth) return const SizedBox(width: 36, height: 44);

          final date = DateTime(focused.year, focused.month, day);
          final isToday = DateUtils.isSameDay(date, today);
          final isSelected = selected != null && DateUtils.isSameDay(date, selected!);
          final hasMemory = memoryDays.contains(day);

          return GestureDetector(
            onTap: () => onDayTap(date),
            child: SizedBox(
              width: 36, height: 44,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.accent
                          : isToday
                              ? AppColors.accentSoft
                              : Colors.transparent,
                      border: isToday && !isSelected
                          ? Border.all(color: AppColors.accent, width: 1.5)
                          : null,
                    ),
                    child: Center(
                      child: Text('$day',
                          style: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.normal,
                          )),
                    ),
                  ),
                  if (hasMemory)
                    Container(
                      width: 4, height: 4,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: const BoxDecoration(
                          color: AppColors.memoryGreen, shape: BoxShape.circle),
                    ),
                ],
              ),
            ),
          );
        }),
      )),
    );
  }
}

// ── Todo Tab ──────────────────────────────────────────────────────────────────

class TodoTab extends StatelessWidget {
  const TodoTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder(
        valueListenable: DatabaseService.instance.tasksListenable,
        builder: (context, _, __) {
          final tasks = DatabaseService.instance.getAllTasks();
          final pending = tasks.where((t) => !t.isDone).toList();
          final done = tasks.where((t) => t.isDone).toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Text('وظایف',
                            style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 28, fontWeight: FontWeight.w800)),
                        const Spacer(),
                        _IconBtn(
                          icon: Icons.add_circle_rounded,
                          color: AppColors.taskBlue,
                          onTap: () => _showAddTask(context),
                        ),
                      ]),
                      const SizedBox(height: 4),
                      Text('${pending.length} کار باقی‌مانده',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 20),
                      _ProgressBar(total: tasks.length, done: done.length),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: pending.isEmpty
                    ? SliverToBoxAdapter(child: _EmptyState(
                        emoji: '🎉',
                        message: 'همه کارها انجام شده!',
                        sub: 'یه کار جدید اضافه کن',
                      ))
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => _TaskCard(
                            task: pending[i],
                            onToggle: () => _toggleTask(context, pending[i]),
                            onDelete: () => DatabaseService.instance.deleteTask(pending[i].id),
                          ),
                          childCount: pending.length,
                        ),
                      ),
              ),
              if (done.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                    child: Row(children: [
                      const Text('انجام شده',
                          style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.memoryGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${done.length}',
                            style: const TextStyle(
                                color: AppColors.memoryGreen,
                                fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ]),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _TaskCard(
                        task: done[i],
                        onToggle: () => _toggleTask(context, done[i]),
                        onDelete: () => DatabaseService.instance.deleteTask(done[i].id),
                      ),
                      childCount: done.length,
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }

  void _toggleTask(BuildContext context, TaskModel task) {
    if (!task.isDone) {
      _showCompleteDialog(context, task);
    } else {
      task.isDone = false;
      task.completedAt = null;
      task.memoryNote = null;
      DatabaseService.instance.updateTask(task);
    }
  }

  void _showCompleteDialog(BuildContext context, TaskModel task) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          top: 24, left: 24, right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            )),
            const SizedBox(height: 20),
            const Row(children: [
              Text('🎉', style: TextStyle(fontSize: 24)),
              SizedBox(width: 10),
              Text('انجام دادی!',
                  style: TextStyle(
                      color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 6),
            const Text('می‌خوای این رو به خاطراتت اضافه کنی؟',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'چطور بود؟ (اختیاری)',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    task.isDone = true;
                    task.completedAt = DateTime.now();
                    DatabaseService.instance.updateTask(task);
                    Navigator.pop(ctx);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('بدون یادداشت'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    final note = ctrl.text.trim().isEmpty ? 'انجام شد ✅' : ctrl.text.trim();
                    task.isDone = true;
                    task.completedAt = DateTime.now();
                    task.memoryNote = note;
                    await DatabaseService.instance.updateTask(task);
                    // ذخیره به عنوان خاطره
                    await DatabaseService.instance.addMemory(MemoryModel(
                      id: const Uuid().v4(),
                      date: DateTime.now(),
                      content: '${task.title}\n\n$note',
                      type: MemoryType.task,
                      mood: '✅',
                      linkedTaskId: task.id,
                    ));
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.memoryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('ذخیره در خاطرات', style: TextStyle(fontSize: 12)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  void _showAddTask(BuildContext context) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          top: 24, left: 24, right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
            )),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerRight,
              child: Text('وظیفه جدید',
                  style: TextStyle(
                      color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              autofocus: true,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'چیکار باید بکنی؟',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (v) async {
                if (v.trim().isNotEmpty) {
                  await DatabaseService.instance.addTask(TaskModel(
                    id: const Uuid().v4(),
                    title: v.trim(),
                    createdAt: DateTime.now(),
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                }
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (ctrl.text.trim().isNotEmpty) {
                    await DatabaseService.instance.addTask(TaskModel(
                      id: const Uuid().v4(),
                      title: ctrl.text.trim(),
                      createdAt: DateTime.now(),
                    ));
                    if (ctx.mounted) Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.taskBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('اضافه کن', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Task Card ─────────────────────────────────────────────────────────────────

class _TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _TaskCard({required this.task, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.danger.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: task.isDone ? AppColors.memoryGreen.withOpacity(0.3) : AppColors.border,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22, height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: task.isDone ? AppColors.memoryGreen : Colors.transparent,
                        border: Border.all(
                          color: task.isDone ? AppColors.memoryGreen : AppColors.textSecondary,
                          width: 2,
                        ),
                      ),
                      child: task.isDone
                          ? const Icon(Icons.check, size: 14, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(task.title,
                          style: TextStyle(
                            color: task.isDone ? AppColors.textSecondary : AppColors.textPrimary,
                            fontSize: 15,
                            decoration: task.isDone ? TextDecoration.lineThrough : null,
                            decorationColor: AppColors.textSecondary,
                          )),
                    ),
                    if (task.memoryNote != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.taskBlue.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('📖 خاطره',
                            style: TextStyle(
                                color: AppColors.taskBlue,
                                fontSize: 10, fontWeight: FontWeight.w600)),
                      ),
                  ]),
                  if (task.memoryNote != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(task.memoryNote!,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Progress Bar ──────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  final int total, done;
  const _ProgressBar({required this.total, required this.done});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : done / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Text('پیشرفت امروز',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const Spacer(),
          Text('$done از $total',
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation(AppColors.memoryGreen),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}

// ── Shared Widgets ────────────────────────────────────────────────────────────

class _GlowDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10, height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.accent,
        boxShadow: [
          BoxShadow(color: AppColors.accent.withOpacity(0.6), blurRadius: 8, spreadRadius: 2),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  const _IconBtn({required this.icon, required this.onTap, this.color = AppColors.textSecondary});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, color: color, size: 28),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
    ]);
  }
}

class _EmptyState extends StatelessWidget {
  final String emoji, message, sub;
  const _EmptyState({required this.emoji, required this.message, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(message,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(sub, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}
