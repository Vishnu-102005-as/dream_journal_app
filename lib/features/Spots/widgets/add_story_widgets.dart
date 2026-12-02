import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class AddStoryHeader extends StatelessWidget {
  const AddStoryHeader({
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
          'Add story',
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.darkText,
            fontWeight: FontWeight.w600,
            fontSize: ScreenSize.width(context, 0.065),
          ),
        ),
      ],
    );
  }
}

class StoryDatePickerField extends StatelessWidget {
  const StoryDatePickerField({
    required this.dateLabel,
    required this.onTap,
    super.key,
  });

  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose date',
          style: GoogleFonts.inter(
            color: AppColors.lightText,
            fontSize: ScreenSize.width(context, 0.036),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: ScreenSize.height(context, 0.01)),
        Material(
          color: AppColors.field,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: ScreenSize.width(context, 0.04),
                vertical: ScreenSize.height(context, 0.016),
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    color: AppColors.lightBody,
                    size: ScreenSize.width(context, 0.045),
                  ),
                  SizedBox(width: ScreenSize.width(context, 0.03)),
                  Expanded(
                    child: Text(
                      dateLabel,
                      style: GoogleFonts.inter(
                        color: AppColors.lightText,
                        fontSize: ScreenSize.width(context, 0.036),
                        fontWeight: FontWeight.w500,
                      ),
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
        SizedBox(height: ScreenSize.height(context, 0.008)),
        Text(
          'This story will be auto-sorted by the selected date.',
          style: GoogleFonts.inter(
            color: AppColors.lightMuted,
            fontSize: ScreenSize.width(context, 0.029),
          ),
        ),
      ],
    );
  }
}

class StoryMediaSelector extends StatelessWidget {
  const StoryMediaSelector({
    required this.selectedType,
    required this.onSelectType,
    super.key,
  });

  final String? selectedType;
  final ValueChanged<String> onSelectType;

  static const _options = [
    ('photo', Icons.image_outlined, 'Photo'),
    ('video', Icons.videocam_outlined, 'Video'),
    ('voice', Icons.mic_none_outlined, 'Voice'),
    ('text', Icons.title_rounded, 'Text'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: 'Add media ',
            style: GoogleFonts.inter(
              color: AppColors.lightText,
              fontSize: ScreenSize.width(context, 0.036),
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: '(optional)',
                style: GoogleFonts.inter(
                  color: AppColors.lightMuted,
                  fontSize: ScreenSize.width(context, 0.034),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: ScreenSize.height(context, 0.012)),
        Row(
          children: List.generate(_options.length, (index) {
            final option = _options[index];
            final isSelected = selectedType == option.$1;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == _options.length - 1
                      ? 0
                      : ScreenSize.width(context, 0.022),
                ),
                child: Material(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : AppColors.field,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => onSelectType(option.$1),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: ScreenSize.height(context, 0.018),
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            option.$2,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.lightBody,
                            size: ScreenSize.width(context, 0.055),
                          ),
                          SizedBox(height: ScreenSize.height(context, 0.008)),
                          Text(
                            option.$3,
                            style: GoogleFonts.inter(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.lightMuted,
                              fontSize: ScreenSize.width(context, 0.03),
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class StoryTextField extends StatelessWidget {
  const StoryTextField({
    required this.controller,
    required this.characterCount,
    this.maxLength = 1000,
    super.key,
  });

  final TextEditingController controller;
  final int characterCount;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Story',
          style: GoogleFonts.inter(
            color: AppColors.lightText,
            fontSize: ScreenSize.width(context, 0.036),
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: ScreenSize.height(context, 0.01)),
        Container(
          height: ScreenSize.height(context, 0.24),
          padding: EdgeInsets.fromLTRB(
            ScreenSize.width(context, 0.04),
            ScreenSize.height(context, 0.014),
            ScreenSize.width(context, 0.04),
            ScreenSize.height(context, 0.012),
          ),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  maxLines: null,
                  expands: true,
                  maxLength: maxLength,
                  textAlignVertical: TextAlignVertical.top,
                  style: GoogleFonts.inter(
                    color: AppColors.lightText,
                    fontSize: ScreenSize.width(context, 0.035),
                    height: 1.45,
                  ),
                  decoration: InputDecoration(
                    hintText: 'What happened in your dream?',
                    hintStyle: GoogleFonts.inter(
                      color: AppColors.placeholder,
                      fontSize: ScreenSize.width(context, 0.035),
                    ),
                    border: InputBorder.none,
                    counterText: '',
                    isCollapsed: true,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Text(
                  '$characterCount/$maxLength',
                  style: GoogleFonts.inter(
                    color: AppColors.lightMuted,
                    fontSize: ScreenSize.width(context, 0.028),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SaveStoryButton extends StatelessWidget {
  const SaveStoryButton({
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
                  Icons.save_outlined,
                  color: AppColors.white,
                  size: ScreenSize.width(context, 0.048),
                ),
                SizedBox(width: ScreenSize.width(context, 0.022)),
                Text(
                  'Save story',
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
