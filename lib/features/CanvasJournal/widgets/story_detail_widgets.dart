import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class StoryDetailHero extends StatelessWidget {
  const StoryDetailHero({
    required this.onBackTap,
    required this.onMoreTap,
    super.key,
  });

  final VoidCallback onBackTap;
  final VoidCallback onMoreTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ScreenSize.height(context, 0.37),
      width: double.infinity,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.storyHeroGradient,
        ),
        child: Stack(
          children: [
            Positioned(
              top: ScreenSize.height(context, 0.08),
              left: ScreenSize.width(context, 0.2),
              child: const _HeroStar(size: 3),
            ),
            Positioned(
              top: ScreenSize.height(context, 0.07),
              right: ScreenSize.width(context, 0.34),
              child: const _HeroStar(size: 2.5),
            ),
            Positioned(
              top: ScreenSize.height(context, 0.13),
              right: ScreenSize.width(context, 0.17),
              child: const _HeroStar(size: 3.5),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _CastleCloudsPainter(),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ScreenSize.width(context, 0.04),
                  vertical: ScreenSize.height(context, 0.012),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _HeroCircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: onBackTap,
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: ScreenSize.width(context, 0.045),
                        vertical: ScreenSize.height(context, 0.008),
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightText.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Dream story',
                        style: GoogleFonts.cormorantGaramond(
                          color: AppColors.white,
                          fontSize: ScreenSize.width(context, 0.045),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _HeroCircleButton(
                      icon: Icons.more_horiz_rounded,
                      onTap: onMoreTap,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStar extends StatelessWidget {
  const _HeroStar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _HeroCircleButton extends StatelessWidget {
  const _HeroCircleButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.width(context, 0.105);

    return Material(
      color: AppColors.lightText.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: AppColors.white,
            size: ScreenSize.width(context, 0.045),
          ),
        ),
      ),
    );
  }
}

class _CastleCloudsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final castlePaint = Paint()..color = AppColors.storyCastle;
    final centerX = size.width * 0.49;
    final baseY = size.height * 0.84;

    final castlePath = Path()
      ..moveTo(centerX - size.width * 0.11, baseY)
      ..lineTo(centerX - size.width * 0.11, size.height * 0.56)
      ..lineTo(centerX - size.width * 0.09, size.height * 0.49)
      ..lineTo(centerX - size.width * 0.07, size.height * 0.56)
      ..lineTo(centerX - size.width * 0.055, size.height * 0.56)
      ..lineTo(centerX - size.width * 0.055, size.height * 0.45)
      ..lineTo(centerX - size.width * 0.025, size.height * 0.28)
      ..lineTo(centerX + size.width * 0.005, size.height * 0.45)
      ..lineTo(centerX + size.width * 0.005, size.height * 0.52)
      ..lineTo(centerX + size.width * 0.035, size.height * 0.52)
      ..lineTo(centerX + size.width * 0.035, size.height * 0.43)
      ..lineTo(centerX + size.width * 0.065, size.height * 0.37)
      ..lineTo(centerX + size.width * 0.095, size.height * 0.43)
      ..lineTo(centerX + size.width * 0.095, baseY)
      ..close();

    canvas.drawPath(castlePath, castlePaint);

    final cloudPaint = Paint()..color = AppColors.storyClouds;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.16, size.height * 0.88),
        width: size.width * 0.52,
        height: size.height * 0.22,
      ),
      cloudPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.52, size.height * 0.9),
        width: size.width * 0.56,
        height: size.height * 0.2,
      ),
      cloudPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.86, size.height * 0.88),
        width: size.width * 0.48,
        height: size.height * 0.22,
      ),
      cloudPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.88, size.width, size.height * 0.15),
      cloudPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class StoryMetaRow extends StatelessWidget {
  const StoryMetaRow({
    required this.dateLabel,
    required this.mediaIcon,
    required this.mediaLabel,
    super.key,
  });

  final String dateLabel;
  final IconData mediaIcon;
  final String mediaLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.calendar_today_outlined,
          color: AppColors.lightMuted,
          size: ScreenSize.width(context, 0.038),
        ),
        SizedBox(width: ScreenSize.width(context, 0.018)),
        Text(
          dateLabel,
          style: GoogleFonts.inter(
            color: AppColors.lightMuted,
            fontSize: ScreenSize.width(context, 0.032),
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Icon(
          mediaIcon,
          color: AppColors.lightMuted,
          size: ScreenSize.width(context, 0.04),
        ),
        SizedBox(width: ScreenSize.width(context, 0.015)),
        Text(
          mediaLabel,
          style: GoogleFonts.inter(
            color: AppColors.lightMuted,
            fontSize: ScreenSize.width(context, 0.032),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class StoryAudioPlayerCard extends StatelessWidget {
  const StoryAudioPlayerCard({
    required this.isPlaying,
    required this.durationLabel,
    required this.onTogglePlay,
    super.key,
  });

  final bool isPlaying;
  final String durationLabel;
  final VoidCallback onTogglePlay;

  static const _bars = [
    0.2,
    0.45,
    0.3,
    0.7,
    0.4,
    0.9,
    0.55,
    0.35,
    0.85,
    0.5,
    0.75,
    0.4,
    0.6,
    0.3,
    0.5,
    0.25,
    0.45,
    0.2,
    0.35,
    0.2,
  ];

  @override
  Widget build(BuildContext context) {
    final playSize = ScreenSize.width(context, 0.11);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenSize.width(context, 0.035),
        vertical: ScreenSize.height(context, 0.014),
      ),
      decoration: BoxDecoration(
        color: AppColors.row,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTogglePlay,
              child: SizedBox(
                width: playSize,
                height: playSize,
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: AppColors.white,
                  size: ScreenSize.width(context, 0.055),
                ),
              ),
            ),
          ),
          SizedBox(width: ScreenSize.width(context, 0.035)),
          Expanded(
            child: SizedBox(
              height: ScreenSize.height(context, 0.032),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: List.generate(_bars.length, (index) {
                  final active = isPlaying || index < 10;
                  return Container(
                    width: ScreenSize.width(context, 0.006),
                    height: ScreenSize.height(context, 0.03) * _bars[index],
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
            ),
          ),
          SizedBox(width: ScreenSize.width(context, 0.03)),
          Text(
            durationLabel,
            style: GoogleFonts.inter(
              color: AppColors.lightMuted,
              fontSize: ScreenSize.width(context, 0.032),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class EditStoryButton extends StatelessWidget {
  const EditStoryButton({
    required this.onPressed,
    super.key,
  });

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.edit_outlined,
                  color: AppColors.white,
                  size: ScreenSize.width(context, 0.048),
                ),
                SizedBox(width: ScreenSize.width(context, 0.022)),
                Text(
                  'Edit story',
                  style: GoogleFonts.inter(
                    color: AppColors.white,
                    fontSize: ScreenSize.width(context, 0.038),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
