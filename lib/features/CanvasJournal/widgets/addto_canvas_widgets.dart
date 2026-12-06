import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class PopupDragHandle extends StatelessWidget {
  const PopupDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: ScreenSize.width(context, 0.1),
        height: ScreenSize.height(context, 0.0045),
        decoration: BoxDecoration(
          color: AppColors.borderStrong,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class AddToCanvasHeader extends StatelessWidget {
  const AddToCanvasHeader({
    required this.onClose,
    super.key,
  });

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Add to canvas',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.cormorantGaramond(
              color: AppColors.lightText,
              fontSize: ScreenSize.width(context, 0.07),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          onPressed: onClose,
          icon: Icon(
            Icons.close,
            color: AppColors.lightBody2,
            size: ScreenSize.width(context, 0.055),
          ),
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}

class AddToCanvasOptionTile extends StatelessWidget {
  const AddToCanvasOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeSize = ScreenSize.width(context, 0.11);

    return Material(
      color: AppColors.row,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ScreenSize.width(context, 0.04),
            vertical: ScreenSize.height(context, 0.018),
          ),
          child: Row(
            children: [
              Container(
                width: badgeSize,
                height: badgeSize,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: AppColors.white,
                  size: ScreenSize.width(context, 0.052),
                ),
              ),
              SizedBox(width: ScreenSize.width(context, 0.04)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        color: AppColors.lightText,
                        fontSize: ScreenSize.width(context, 0.038),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.003)),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        color: AppColors.lightMuted,
                        fontSize: ScreenSize.width(context, 0.031),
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
