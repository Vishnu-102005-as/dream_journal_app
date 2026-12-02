import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/screen_size.dart';
import 'widgets/canvas_background.dart';
import 'widgets/canvas_voice_widgets.dart';

class CanvasVoiceScreen extends StatefulWidget {
  const CanvasVoiceScreen({
    this.onSave,
    super.key,
  });

  final ValueChanged<Duration>? onSave;

  @override
  State<CanvasVoiceScreen> createState() => _CanvasVoiceScreenState();
}

class _CanvasVoiceScreenState extends State<CanvasVoiceScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _timer;

  Duration _elapsed = Duration.zero;
  bool _isRecording = true;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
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
    if (!_isRecording) return 'Stopped';
    if (_isPaused) return 'Paused';
    return 'Recording...';
  }

  void _handleToggleStopRecord() {
    setState(() {
      if (_isRecording) {
        _isRecording = false;
        _isPaused = false;
        _pulseController.stop();
      } else {
        _elapsed = Duration.zero;
        _isRecording = true;
        _isPaused = false;
        _pulseController.repeat(reverse: true);
        _startTimer();
      }
    });
  }

  void _handleTogglePause() {
    if (!_isRecording) return;

    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _pulseController.stop();
      } else {
        _pulseController.repeat(reverse: true);
      }
    });
  }

  void _handleCancel() {
    _timer?.cancel();
    Navigator.of(context).pop();
  }

  void _handleSave() {
    _timer?.cancel();
    if (widget.onSave != null) {
      widget.onSave!(_elapsed);
    } else {
      Navigator.of(context).pop(_elapsed);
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
                  return VoiceWaveformOrb(
                    isActive: isActive,
                    pulse: _pulseController.value,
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
