import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class CanvasHeader extends StatelessWidget {
  const CanvasHeader({
    required this.onSettingsTap,
    this.onBackTap,
    this.title = 'Canvas Journal',
    super.key,
  });

  final VoidCallback onSettingsTap;
  final VoidCallback? onBackTap;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenSize.width(context, 0.055),
        vertical: ScreenSize.height(context, 0.015),
      ),
      child: Row(
        children: [
          if (onBackTap != null)
            Padding(
              padding: EdgeInsets.only(right: ScreenSize.width(context, 0.015)),
              child: IconButton(
                onPressed: onBackTap,
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.darkText,
                  size: ScreenSize.width(context, 0.045),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
          Icon(
            Icons.nightlight_round,
            color: AppColors.darkText,
            size: ScreenSize.width(context, 0.055),
          ),
          SizedBox(width: ScreenSize.width(context, 0.03)),
          Text(
            title,
            style: GoogleFonts.cormorantGaramond(
              color: AppColors.darkText,
              fontWeight: FontWeight.w600,
              fontSize: ScreenSize.width(context, 0.062),
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: onSettingsTap,
            icon: Icon(
              Icons.wb_sunny_outlined,
              color: AppColors.darkText,
              size: ScreenSize.width(context, 0.055),
            ),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
