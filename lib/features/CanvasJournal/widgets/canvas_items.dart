import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class CanvasPin extends StatelessWidget {
  const CanvasPin({super.key});

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.width(context, 0.028);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.pin,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}

class CanvasPhotoCard extends StatelessWidget {
  const CanvasPhotoCard({
    required this.width,
    required this.height,
    this.imagePath,
    this.rotation = 0,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final double width;
  final double height;
  final String? imagePath;
  final double rotation;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null && File(imagePath!).existsSync();

    return Transform.rotate(
      angle: rotation,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          GestureDetector(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Container(
              width: width,
              height: height,
              padding: EdgeInsets.all(ScreenSize.width(context, 0.018)),
              decoration: BoxDecoration(
                color: AppColors.photoFrame,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.32),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: hasImage
                    ? Image.file(
                        File(imagePath!),
                        fit: BoxFit.cover,
                      )
                    : const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppColors.violetOceanGradient,
                        ),
                      ),
              ),
            ),
          ),
          Positioned(
            top: -ScreenSize.width(context, 0.014),
            child: const CanvasPin(),
          ),
        ],
      ),
    );
  }
}

class CanvasVideoCard extends StatelessWidget {
  const CanvasVideoCard({
    required this.width,
    required this.height,
    this.durationLabel = '0:24',
    this.rotation = 0,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final double width;
  final double height;
  final String durationLabel;
  final double rotation;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          GestureDetector(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Container(
              width: width,
              height: height,
              padding: EdgeInsets.all(ScreenSize.width(context, 0.018)),
              decoration: BoxDecoration(
                color: AppColors.photoFrame,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.32),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.cityCloudsGradient,
                      ),
                    ),
                    Center(
                      child: Container(
                        width: ScreenSize.width(context, 0.1),
                        height: ScreenSize.width(context, 0.1),
                        decoration: BoxDecoration(
                          color: AppColors.lightText.withValues(alpha: 0.72),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: AppColors.white,
                          size: ScreenSize.width(context, 0.055),
                        ),
                      ),
                    ),
                    Positioned(
                      right: ScreenSize.width(context, 0.02),
                      bottom: ScreenSize.width(context, 0.02),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: ScreenSize.width(context, 0.02),
                          vertical: ScreenSize.height(context, 0.003),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightText.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          durationLabel,
                          style: GoogleFonts.inter(
                            color: AppColors.white,
                            fontSize: ScreenSize.width(context, 0.025),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -ScreenSize.width(context, 0.014),
            child: const CanvasPin(),
          ),
        ],
      ),
    );
  }
}

class CanvasTextNoteCard extends StatelessWidget {
  const CanvasTextNoteCard({
    required this.text,
    required this.width,
    required this.height,
    this.rotation = 0,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final String text;
  final double width;
  final double height;
  final double rotation;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          GestureDetector(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Container(
              width: width,
              height: height,
              padding: EdgeInsets.symmetric(
                horizontal: ScreenSize.width(context, 0.04),
                vertical: ScreenSize.height(context, 0.02),
              ),
              decoration: BoxDecoration(
                color: AppColors.stickyNote,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  text,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.caveat(
                    color: AppColors.lightBody,
                    fontSize: ScreenSize.width(context, 0.048),
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: -ScreenSize.width(context, 0.014),
            child: const CanvasPin(),
          ),
        ],
      ),
    );
  }
}

class CanvasVoiceNoteCard extends StatelessWidget {
  const CanvasVoiceNoteCard({
    required this.width,
    this.durationLabel = '0:18',
    this.rotation = 0,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  final double width;
  final String durationLabel;
  final double rotation;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  static const _barHeights = [
    0.25,
    0.45,
    0.35,
    0.75,
    0.5,
    0.9,
    0.6,
    0.35,
    0.8,
    0.55,
    0.95,
    0.45,
    0.7,
    0.4,
    0.6,
    0.3,
  ];

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          width: width,
          padding: EdgeInsets.symmetric(
            horizontal: ScreenSize.width(context, 0.035),
            vertical: ScreenSize.height(context, 0.013),
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.homeTile2,
                AppColors.primary,
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.mic_none_outlined,
                color: AppColors.darkText,
                size: ScreenSize.width(context, 0.045),
              ),
              SizedBox(width: ScreenSize.width(context, 0.025)),
              Expanded(
                child: SizedBox(
                  height: ScreenSize.height(context, 0.024),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: _barHeights.map((factor) {
                      return Container(
                        width: ScreenSize.width(context, 0.006),
                        height: ScreenSize.height(context, 0.022) * factor,
                        decoration: BoxDecoration(
                          color: AppColors.darkText.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              SizedBox(width: ScreenSize.width(context, 0.025)),
              Text(
                durationLabel,
                style: GoogleFonts.inter(
                  color: AppColors.darkText,
                  fontSize: ScreenSize.width(context, 0.03),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
