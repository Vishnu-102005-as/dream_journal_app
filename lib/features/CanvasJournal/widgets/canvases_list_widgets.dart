import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class CanvasesListHeader extends StatelessWidget {
  const CanvasesListHeader({
    required this.onBackTap,
    required this.onAddTap,
    super.key,
  });

  final VoidCallback onBackTap;
  final VoidCallback onAddTap;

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
          Expanded(
            child: Text(
              'All Canvases',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cormorantGaramond(
                color: AppColors.darkText,
                fontWeight: FontWeight.w600,
                fontSize: ScreenSize.width(context, 0.064),
              ),
            ),
          ),
          Material(
            color: AppColors.addButton,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onAddTap,
              child: SizedBox(
                width: ScreenSize.width(context, 0.095),
                height: ScreenSize.width(context, 0.095),
                child: Icon(
                  Icons.add,
                  color: AppColors.white,
                  size: ScreenSize.width(context, 0.055),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CanvasListTile extends StatelessWidget {
  const CanvasListTile({
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
    this.onLongPress,
    super.key,
  });

  final String title;
  final String subtitle;
  final Gradient gradient;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.row,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: EdgeInsets.all(ScreenSize.width(context, 0.032)),
          child: Row(
            children: [
              Container(
                width: ScreenSize.width(context, 0.14),
                height: ScreenSize.width(context, 0.14),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.auto_awesome_mosaic_outlined,
                  color: AppColors.white,
                  size: ScreenSize.width(context, 0.06),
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
                        fontSize: ScreenSize.width(context, 0.038),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.004)),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        color: AppColors.lightMuted,
                        fontSize: ScreenSize.width(context, 0.03),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.lightMuted,
                size: ScreenSize.width(context, 0.055),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
