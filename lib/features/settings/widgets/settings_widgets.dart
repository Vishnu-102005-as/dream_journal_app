import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class SettingsHeader extends StatelessWidget {
  const SettingsHeader({
    required this.onBackTap,
    super.key,
  });

  final VoidCallback onBackTap;

  @override
  Widget build(BuildContext context) {
    return Row(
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
          'Settings',
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.darkText,
            fontWeight: FontWeight.w600,
            fontSize: ScreenSize.width(context, 0.068),
          ),
        ),
      ],
    );
  }
}

class SettingsSectionTitle extends StatelessWidget {
  const SettingsSectionTitle({
    required this.icon,
    required this.title,
    super.key,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.lightMuted,
          size: ScreenSize.width(context, 0.038),
        ),
        SizedBox(width: ScreenSize.width(context, 0.018)),
        Text(
          title,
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

class SettingsToggleTile extends StatelessWidget {
  const SettingsToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ScreenSize.width(context, 0.042),
        vertical: ScreenSize.height(context, 0.016),
      ),
      decoration: BoxDecoration(
        color: AppColors.row,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: AppColors.lightText,
                    fontSize: ScreenSize.width(context, 0.037),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: ScreenSize.height(context, 0.003)),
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
          SizedBox(width: ScreenSize.width(context, 0.02)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.white,
            activeTrackColor: AppColors.primary,
            inactiveThumbColor: AppColors.white,
            inactiveTrackColor: AppColors.borderStrong,
          ),
        ],
      ),
    );
  }
}

class SettingsActionTile extends StatelessWidget {
  const SettingsActionTile({
    required this.title,
    required this.onTap,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.row,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ScreenSize.width(context, 0.042),
            vertical: ScreenSize.height(context, 0.018),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        color: AppColors.lightText,
                        fontSize: ScreenSize.width(context, 0.037),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: ScreenSize.height(context, 0.003)),
                      Text(
                        subtitle!,
                        style: GoogleFonts.inter(
                          color: AppColors.lightMuted,
                          fontSize: ScreenSize.width(context, 0.03),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.lightMuted,
                size: ScreenSize.width(context, 0.052),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
