import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../core/theme/screen_size.dart';
import 'widgets/canvas_background.dart';
import 'widgets/canvas_voice_widgets.dart';

class VoiceRecordingResult {
  const VoiceRecordingResult({
    required this.filePath,
    required this.duration,
  });

  final String filePath;
  final Duration duration;
}

class CanvasVoiceScreen extends StatefulWidget {
  const CanvasVoiceScreen({
    this.onSave,
    super.key,
  });

  final ValueChanged<VoiceRecordingResult>? onSave;

  @override
  State<CanvasVoiceScreen> createState() => _CanvasVoiceScreenState();
}

class _CanvasVoiceScreenState extends State<CanvasVoiceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  final AudioRecorder _recorder = AudioRecorder();

  Timer? _timer;
  StreamSubscription<Amplitude>? _amplitudeSub;

  Duration _elapsed = Duration.zero;
  bool _isRecording = false;
  bool _isPaused = false;
  bool _permissionDenied = false;
  double _amplitudeLevel = 0.0;
  String? _outputPath;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _startRecording();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _amplitudeSub?.cancel();
    _pulseController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        if (!mounted) return;
        setState(() {
          _permissionDenied = true;
          _isRecording = false;
        });
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final filePath = p.join(
        tempDir.path,
        'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );

      await _recorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: filePath,
      );

      _amplitudeSub?.cancel();
      _amplitudeSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 120))
          .listen((amp) {
        if (!mounted) return;
        final normalized = ((amp.current + 50) / 50).clamp(0.0, 1.0);
        setState(() {
          _amplitudeLevel = normalized;
        });
      });

      if (!mounted) return;
      setState(() {
        _outputPath = filePath;
        _elapsed = Duration.zero;
        _isRecording = true;
        _isPaused = false;
        _permissionDenied = false;
      });
      _pulseController.repeat(reverse: true);
      _startTimer();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _permissionDenied = true;
        _isRecording = false;
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_isRecording || _isPaused) return;
      setState(() {
        _elapsed += const Duration(seconds: 1);
      });
    });
  }

  String get _statusText {
    if (_permissionDenied) return 'Microphone permission required';
    if (!_isRecording) return _outputPath != null ? 'Recorded' : 'Ready';
    if (_isPaused) return 'Paused';
    return 'Recording...';
  }

  Future<void> _handleToggleStopRecord() async {
    if (_isRecording) {
      _timer?.cancel();
      _amplitudeSub?.cancel();
      _pulseController.stop();
      final path = await _recorder.stop();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _isPaused = false;
        if (path != null) _outputPath = path;
      });
    } else {
      await _startRecording();
    }
  }

  Future<void> _handleTogglePause() async {
    if (!_isRecording) return;

    if (_isPaused) {
      await _recorder.resume();
      if (!mounted) return;
      _pulseController.repeat(reverse: true);
      setState(() => _isPaused = false);
    } else {
      await _recorder.pause();
      if (!mounted) return;
      _pulseController.stop();
      setState(() => _isPaused = true);
    }
  }

  Future<void> _handleCancel() async {
    _timer?.cancel();
    _amplitudeSub?.cancel();
    if (_isRecording) {
      await _recorder.stop();
    }
    if (_outputPath != null) {
      final file = File(_outputPath!);
      if (await file.exists()) {
        await file.delete();
      }
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _handleSave() async {
    _timer?.cancel();
    _amplitudeSub?.cancel();

    String? finalPath = _outputPath;
    if (_isRecording) {
      finalPath = await _recorder.stop() ?? _outputPath;
    }

    if (!mounted) return;
    if (finalPath == null || !File(finalPath).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No audio recorded to save')),
      );
      return;
    }

    final result = VoiceRecordingResult(
      filePath: finalPath,
      duration: _elapsed,
    );
    if (widget.onSave != null) {
      widget.onSave!(result);
    } else {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isActive = _isRecording && !_isPaused;

    return Scaffold(
      body: CanvasBackground(
        child: SafeArea(
          child: Column(
            children: [
              VoiceNoteHeader(onBackTap: _handleCancel),
              const Spacer(flex: 2),
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final pulse = isActive
                      ? (_amplitudeLevel > 0
                          ? _amplitudeLevel
                          : _pulseController.value)
                      : 0.0;
                  return VoiceWaveformOrb(
                    isActive: isActive,
                    pulse: pulse,
                  );
                },
              ),
              SizedBox(height: ScreenSize.height(context, 0.03)),
              VoiceTimerDisplay(
                elapsed: _elapsed,
                statusText: _statusText,
              ),
              SizedBox(height: ScreenSize.height(context, 0.045)),
              VoiceControlBar(
                isRecording: _isRecording,
                isPaused: _isPaused,
                onCancel: _handleCancel,
                onToggleStopRecord: _handleToggleStopRecord,
                onTogglePause: _handleTogglePause,
              ),
              const Spacer(flex: 2),
              VoiceSaveButton(onPressed: _handleSave),
              SizedBox(height: ScreenSize.height(context, 0.04)),
            ],
          ),
        ),
      ),
    );
  }
}
