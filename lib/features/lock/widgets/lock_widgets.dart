import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';


class AppLockBackground extends StatelessWidget {
  const AppLockBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: AppColors.darkBackgroundGradient,
      ),
      child: Stack(
        children: [
          Positioned(
            top: ScreenSize.height(context, 0.065),
            left: ScreenSize.width(context, 0.09),
            child: _Star(size: ScreenSize.width(context, 0.005)),
          ),
          Positioned(
            top: ScreenSize.height(context, 0.135),
            left: ScreenSize.width(context, 0.14),
            child: _Star(size: ScreenSize.width(context, 0.005)),
          ),
          Positioned(
            top: ScreenSize.height(context, 0.285),
            left: ScreenSize.width(context, 0.06),
            child: _Star(size: ScreenSize.width(context, 0.00385)),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.darkText,
        shape: BoxShape.circle,
      ),
    );
  }
}

class LockBrandHeader extends StatelessWidget {
  const LockBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.nightlight_round,
          color: AppColors.darkIcon,
          size: ScreenSize.width(context, 0.082),
        ),
        SizedBox(height: ScreenSize.height(context, 0.014)),
        Text(
          'Dream Journal',
          textAlign: TextAlign.center,
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.darkText,
            fontWeight: FontWeight.w600,
            fontSize: textScaler.scale(
              ScreenSize.width(context, 0.077),
            ),
          ),
        ),
        SizedBox(height: ScreenSize.height(context, 0.0024)),
        Text(
          'Your dreams, safely tucked away',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: AppColors.darkMuted,
            fontSize: textScaler.scale(
              ScreenSize.width(context, 0.031),
            ),
          ),
        ),
      ],
    );
  }
}

class PasscodeIndicators extends StatelessWidget {
  const PasscodeIndicators({
    required this.enteredCount,
    super.key,
  });

  final int enteredCount;

  static const int digitCount = 6;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(digitCount, (index) {
        final isFilled = index < enteredCount;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: ScreenSize.width(context, 0.0256),
          height: ScreenSize.width(context, 0.0256),
          margin: EdgeInsets.symmetric(
            horizontal: ScreenSize.width(context, 0.018),
          ),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled ? AppColors.passcodeDot : Colors.transparent,
            border: Border.all(
              color: isFilled
                  ? AppColors.passcodeDot
                  : AppColors.darkMuted2,
              width: ScreenSize.width(context, 0.0026),
            ),
          ),
        );
      }),
    );
  }
}

class PasscodeKeypad extends StatelessWidget {
  const PasscodeKeypad({
    required this.onKeyPressed,
    super.key,
  });

  final ValueChanged<String> onKeyPressed;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'delete'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows.map((row) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: ScreenSize.height(context, 0.012),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: row.map((key) {
              if (key.isEmpty) {
                return SizedBox(
                  width: ScreenSize.width(context, 0.149),
                  height: ScreenSize.width(context, 0.149),
                );
              }

              return KeypadButton(
                label: key == 'delete' ? '' : key,
                icon: key == 'delete' ? Icons.backspace_outlined : null,
                onTap: () {
                  onKeyPressed(key == 'delete' ? 'delete' : key);
                },
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class KeypadButton extends StatelessWidget {
  const KeypadButton({
    required this.onTap,
    this.label = '',
    this.icon,
    super.key,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenSize.width(context, 0.018),
      ),
      child: Material(
        color: AppColors.homeTile2.withValues(alpha: 0.52),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: ScreenSize.width(context, 0.149),
            height: ScreenSize.width(context, 0.149),
            child: Center(
              child: icon != null
                  ? Icon(
                icon,
                color: AppColors.darkText,
                size: ScreenSize.width(context, 0.051),
              )
                  : Text(
                label,
                style: GoogleFonts.inter(
                  color: AppColors.darkText,
                  fontSize: textScaler.scale(
                    ScreenSize.width(context, 0.051),
                  ),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}