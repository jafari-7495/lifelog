import 'dart:io';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class AudioService {
  static AudioService? _instance;
  static AudioService get instance => _instance ??= AudioService._();
  AudioService._();

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  bool _isRecording = false;
  bool _isPlaying = false;
  String? _currentPath;

  bool get isRecording => _isRecording;
  bool get isPlaying => _isPlaying;
  String? get currentPath => _currentPath;

  // ── ضبط ──────────────────────────────────────────────────────────────────────

  Future<bool> hasPermission() async {
    return await _recorder.hasPermission();
  }

  Future<String?> startRecording() async {
    try {
      if (!await hasPermission()) return null;

      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'memory_${DateTime.now().millisecondsSinceEpoch}.m4a';
      _currentPath = p.join(dir.path, 'recordings', fileName);

      // ساخت پوشه اگه وجود نداره
      await Directory(p.dirname(_currentPath!)).create(recursive: true);

      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
        path: _currentPath!,
      );

      _isRecording = true;
      return _currentPath;
    } catch (e) {
      return null;
    }
  }

  Future<String?> stopRecording() async {
    try {
      final path = await _recorder.stop();
      _isRecording = false;
      return path;
    } catch (e) {
      _isRecording = false;
      return null;
    }
  }

  Future<void> cancelRecording() async {
    await _recorder.cancel();
    _isRecording = false;
    // حذف فایل ناقص
    if (_currentPath != null) {
      final file = File(_currentPath!);
      if (await file.exists()) await file.delete();
    }
    _currentPath = null;
  }

  // ── پخش ──────────────────────────────────────────────────────────────────────

  Future<void> playRecording(String path) async {
    try {
      await _player.stop();
      await _player.play(DeviceFileSource(path));
      _isPlaying = true;

      _player.onPlayerComplete.listen((_) {
        _isPlaying = false;
      });
    } catch (_) {}
  }

  Future<void> stopPlaying() async {
    await _player.stop();
    _isPlaying = false;
  }

  Future<Duration?> getDuration(String path) async {
    try {
      await _player.setSource(DeviceFileSource(path));
      return await _player.getDuration();
    } catch (_) {
      return null;
    }
  }

  Stream<Duration> get positionStream => _player.onPositionChanged;

  Future<void> deleteRecording(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  void dispose() {
    _recorder.dispose();
    _player.dispose();
  }
}
