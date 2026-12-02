import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class SpotsHeader extends StatelessWidget {
  const SpotsHeader({
    required this.onSettingsTap,
    super.key,
  });

  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.nightlight_round,
          color: AppColors.darkText,
          size: ScreenSize.width(context, 0.052),
        ),
        SizedBox(width: ScreenSize.width(context, 0.025)),
        Text(
          'Dream Journal',
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.darkText,
            fontWeight: FontWeight.w600,
            fontSize: ScreenSize.width(context, 0.06),
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onSettingsTap,
          icon: Icon(
            Icons.wb_sunny_outlined,
            color: AppColors.darkText,
            size: ScreenSize.width(context, 0.052),
          ),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class SpotsModeSlider extends StatelessWidget {
  const SpotsModeSlider({
    required this.onSelectCanvas,
    super.key,
  });

  final VoidCallback onSelectCanvas;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ScreenSize.height(context, 0.052),
      padding: EdgeInsets.all(ScreenSize.width(context, 0.01)),
      decoration: BoxDecoration(
        color: AppColors.homeTile2.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onSelectCanvas,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      color: AppColors.darkText,
                      size: ScreenSize.width(context, 0.036),
                    ),
                    SizedBox(width: ScreenSize.width(context, 0.015)),
                    Text(
                      'Canvas',
                      style: GoogleFonts.inter(
                        color: AppColors.darkText,
                        fontSize: ScreenSize.width(context, 0.032),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.activeTab,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.menu_rounded,
                    color: AppColors.lightText,
                    size: ScreenSize.width(context, 0.038),
                  ),
                  SizedBox(width: ScreenSize.width(context, 0.015)),
                  Text(
                    'Spots On',
                    style: GoogleFonts.inter(
                      color: AppColors.lightText,
                      fontSize: ScreenSize.width(context, 0.032),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SpotsMonthSelector extends StatelessWidget {
  const SpotsMonthSelector({
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
    super.key,
  });

  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPreviousMonth,
          icon: Icon(
            Icons.chevron_left_rounded,
            color: AppColors.lightBody,
            size: ScreenSize.width(context, 0.06),
          ),
          visualDensity: VisualDensity.compact,
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: ScreenSize.width(context, 0.045),
            vertical: ScreenSize.height(context, 0.01),
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.lightText.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: AppColors.lightBody,
                size: ScreenSize.width(context, 0.04),
              ),
              SizedBox(width: ScreenSize.width(context, 0.02)),
              Text(
                monthLabel,
                style: GoogleFonts.inter(
                  color: AppColors.lightText,
                  fontSize: ScreenSize.width(context, 0.035),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onNextMonth,
          icon: Icon(
            Icons.chevron_right_rounded,
            color: AppColors.lightBody,
            size: ScreenSize.width(context, 0.06),
          ),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class SpotsTimelineEntryTile extends StatelessWidget {
  const SpotsTimelineEntryTile({
    required this.dateLabel,
    required this.title,
    required this.detailIcon,
    required this.detailText,
    required this.timeText,
    required this.gradient,
    required this.isLast,
    required this.onTap,
    super.key,
  });

  final String dateLabel;
  final String title;
  final IconData detailIcon;
  final String detailText;
  final String timeText;
  final Gradient gradient;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dotSize = ScreenSize.width(context, 0.028);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: ScreenSize.width(context, 0.06),
            child: Column(
              children: [
                SizedBox(height: ScreenSize.height(context, 0.004)),
                Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      color: AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: ScreenSize.height(context, 0.02),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateLabel,
                    style: GoogleFonts.inter(
                      color: AppColors.lightMuted,
                      fontSize: ScreenSize.width(context, 0.028),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  SizedBox(height: ScreenSize.height(context, 0.01)),
                  Material(
                    color: AppColors.row,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: EdgeInsets.all(ScreenSize.width(context, 0.03)),
                        child: Row(
                          children: [
                            Container(
                              width: ScreenSize.width(context, 0.16),
                              height: ScreenSize.width(context, 0.14),
                              decoration: BoxDecoration(
                                gradient: gradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            SizedBox(width: ScreenSize.width(context, 0.035)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      color: AppColors.lightText,
                                      fontSize: ScreenSize.width(context, 0.036),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(
                                    height: ScreenSize.height(context, 0.004),
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        detailIcon,
                                        color: AppColors.lightMuted,
                                        size: ScreenSize.width(context, 0.035),
                                      ),
                                      SizedBox(
                                        width: ScreenSize.width(context, 0.012),
                                      ),
                                      Expanded(
                                        child: Text(
                                          detailText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            color: AppColors.lightMuted,
                                            fontSize: ScreenSize.width(
                                              context,
                                              0.029,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    height: ScreenSize.height(context, 0.002),
                                  ),
                                  Text(
                                    timeText,
                                    style: GoogleFonts.inter(
                                      color: AppColors.lightMuted,
                                      fontSize: ScreenSize.width(context, 0.028),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.lightMuted,
                              size: ScreenSize.width(context, 0.05),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SpotsAddStoryButton extends StatelessWidget {
  const SpotsAddStoryButton({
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
                  Icons.add,
                  color: AppColors.white,
                  size: ScreenSize.width(context, 0.05),
                ),
                SizedBox(width: ScreenSize.width(context, 0.02)),
                Text(
                  'Add a story',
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
