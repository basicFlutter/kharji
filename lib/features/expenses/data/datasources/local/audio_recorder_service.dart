import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Abstraction over audio recording for testability and clean separation.
abstract class AudioRecorderGateway {
  Future<bool> hasPermission();
  Future<void> startRecording();
  Future<String?> stopRecording();
  Future<void> cancelRecording();
  Future<void> deleteFile(String? path);
  Future<void> openAppSettings();
  Future<void> dispose();
}

/// Native audio recorder producing lightweight mono AAC (`m4a`) files.
class AudioRecorderService implements AudioRecorderGateway {
  static const MethodChannel _settingsChannel =
      MethodChannel('kharji/app_settings');

  final AudioRecorder _recorder = AudioRecorder();
  String? _currentPath;

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  @override
  Future<void> startRecording() async {
    final tempDir = await getTemporaryDirectory();
    final fileName = 'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    final filePath = p.join(tempDir.path, fileName);
    _currentPath = filePath;

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        numChannels: 1,
        sampleRate: 16000,
        bitRate: 64000,
      ),
      path: filePath,
    );
  }

  @override
  Future<String?> stopRecording() async {
    final path = await _recorder.stop();
    final resolved = path ?? _currentPath;
    _currentPath = null;
    return resolved;
  }

  @override
  Future<void> cancelRecording() async {
    try {
      await _recorder.stop();
    } catch (_) {
      // Ignore if recorder was not actively recording.
    }
    await deleteFile(_currentPath);
    _currentPath = null;
  }

  @override
  Future<void> deleteFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup of temp audio file.
    }
  }

  @override
  Future<void> openAppSettings() async {
    try {
      await _settingsChannel.invokeMethod('openAppSettings');
    } catch (_) {
      // No-op on platforms without native settings channel.
    }
  }

  @override
  Future<void> dispose() => _recorder.dispose();
}
