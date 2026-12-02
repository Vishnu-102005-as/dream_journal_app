import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class VoiceNoteHeader extends StatelessWidget {
  const VoiceNoteHeader({
    required this.onBackTap,
    super.key,
  });

  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenSize.width(context, 0.045),
        vertical: ScreenSize.height(context, 0.015),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackTap,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.darkText,
              size: ScreenSize.width(context, 0.048),
            ),
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(width: ScreenSize.width(context, 0.015)),
          Text(
            'Voice Note',
            style: GoogleFonts.cormorantGaramond(
              color: AppColors.darkText,
              fontWeight: FontWeight.w600,
              fontSize: ScreenSize.width(context, 0.062),
            ),
          ),
          const Spacer(),
          Icon(
            Icons.nightlight_round,
            color: AppColors.darkText,
            size: ScreenSize.width(context, 0.052),
          ),
          SizedBox(width: ScreenSize.width(context, 0.02)),
        ],
      ),
    );
  }
}

class VoiceWaveformOrb extends StatelessWidget {
  const VoiceWaveformOrb({
    required this.isActive,
    this.pulse = 0.0,
    super.key,
  });

  final bool isActive;
  final double pulse;

  static const _barHeights = [
    0.15,
    0.35,
    0.6,
    0.4,
    0.85,
    0.55,
    0.95,
    0.7,
    0.9,
    0.45,
    0.65,
    0.35,
    0.15,
  ];

  @override
  Widget build(BuildContext context) {
    final orbSize = ScreenSize.width(context, 0.44);
    final midRingSize = ScreenSize.width(context, 0.56);
    final outerRingSize = ScreenSize.width(context, 0.68);
    final maxBarHeight = ScreenSize.height(context, 0.065);

    return SizedBox(
      width: outerRingSize,
      height: outerRingSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: outerRingSize,
            height: outerRingSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.voiceRing.withValues(alpha: 0.22),
                width: 1.2,
              ),
              gradient: RadialGradient(
                colors: [
                  AppColors.voiceRing.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Container(
            width: midRingSize,
            height: midRingSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.voiceRing.withValues(alpha: 0.35),
                width: 1.2,
              ),
              gradient: RadialGradient(
                colors: [
                  AppColors.voiceRing.withValues(alpha: 0.16),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Container(
            width: orbSize,
            height: orbSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.addButton,
                  AppColors.voiceCircle,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.voiceRing.withValues(alpha: 0.45),
                  blurRadius: 28,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: List.generate(_barHeights.length, (index) {
                  final base = _barHeights[index];
                  final delta = isActive
                      ? ((index.isEven ? 1 : -1) * 0.12 * pulse)
                      : 0.0;
                  final factor = (base + delta).clamp(0.12, 1.0);

                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: ScreenSize.width(context, 0.008),
                    ),
                    child: Container(
                      width: ScreenSize.width(context, 0.009),
                      height: maxBarHeight * factor,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VoiceTimerDisplay extends StatelessWidget {
  const VoiceTimerDisplay({
    required this.elapsed,
    required this.statusText,
    super.key,
  });

  final Duration elapsed;
  final String statusText;

  String get _formattedTime {
    final minutes = elapsed.inMinutes;
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _formattedTime,
          style: GoogleFonts.inter(
            color: AppColors.darkText,
            fontSize: ScreenSize.width(context, 0.095),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: ScreenSize.height(context, 0.006)),
        Text(
          statusText,
          style: GoogleFonts.inter(
            color: AppColors.darkMuted,
            fontSize: ScreenSize.width(context, 0.036),
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class VoiceControlBar extends StatelessWidget {
  const VoiceControlBar({
    required this.isRecording,
    required this.isPaused,
    required this.onCancel,
    required this.onToggleStopRecord,
    required this.onTogglePause,
    super.key,
  });

  final bool isRecording;
  final bool isPaused;
  final VoidCallback onCancel;
  final VoidCallback onToggleStopRecord;
  final VoidCallback onTogglePause;

  @override
  Widget build(BuildContext context) {
    final sideSize = ScreenSize.width(context, 0.145);
    final centerSize = ScreenSize.width(context, 0.195);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SecondaryControlButton(
          size: sideSize,
          icon: Icons.close_rounded,
          onTap: onCancel,
        ),
        SizedBox(width: ScreenSize.width(context, 0.06)),
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onToggleStopRecord,
            child: Container(
              width: centerSize,
              height: centerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.recordButton,
                    AppColors.stopButton,
                  ],
                ),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.75),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.recordButton.withValues(alpha: 0.45),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                color: AppColors.white,
                size: ScreenSize.width(context, 0.08),
              ),
            ),
          ),
        ),
        SizedBox(width: ScreenSize.width(context, 0.06)),
        _SecondaryControlButton(
          size: sideSize,
          icon: isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
          onTap: onTogglePause,
        ),
      ],
    );
  }
}

class _SecondaryControlButton extends StatelessWidget {
  const _SecondaryControlButton({
    required this.size,
    required this.icon,
    required this.onTap,
  });

  final double size;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.homeTile2.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.darkText.withValues(alpha: 0.2),
            ),
          ),
          child: Icon(
            icon,
            color: AppColors.darkText,
            size: ScreenSize.width(context, 0.055),
          ),
        ),
      ),
    );
  }
}

class VoiceSaveButton extends StatelessWidget {
  const VoiceSaveButton({
    required this.onPressed,
    super.key,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenSize.width(context, 0.06),
      ),
      child: SizedBox(
        width: double.infinity,
        height: ScreenSize.height(context, 0.062),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.addButton,
                AppColors.primary,
              ],
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(30),
              child: Center(
                child: Text(
                  'Save',
                  style: GoogleFonts.inter(
                    color: AppColors.white,
                    fontSize: ScreenSize.width(context, 0.04),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
