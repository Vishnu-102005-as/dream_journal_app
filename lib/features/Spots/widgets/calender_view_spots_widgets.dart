import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class CalendarMonthHeader extends StatelessWidget {
  const CalendarMonthHeader({
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSettingsTap,
    super.key,
  });

  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onPreviousMonth,
          icon: Icon(
            Icons.chevron_left_rounded,
            color: AppColors.darkText,
            size: ScreenSize.width(context, 0.065),
          ),
          visualDensity: VisualDensity.compact,
        ),
        Text(
          monthLabel,
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.darkText,
            fontSize: ScreenSize.width(context, 0.068),
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          onPressed: onNextMonth,
          icon: Icon(
            Icons.chevron_right_rounded,
            color: AppColors.darkText,
            size: ScreenSize.width(context, 0.065),
          ),
          visualDensity: VisualDensity.compact,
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
    );
  }
}

class CalendarMonthGrid extends StatelessWidget {
  const CalendarMonthGrid({
    required this.focusedMonth,
    required this.selectedDay,
    required this.daysWithStories,
    required this.onSelectDay,
    super.key,
  });

  final DateTime focusedMonth;
  final int selectedDay;
  final Set<int> daysWithStories;
  final ValueChanged<int> onSelectDay;

  static const _weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingEmpty = firstDayOfMonth.weekday % 7;
    final totalCells = leadingEmpty + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      children: [
        Row(
          children: _weekdays.map((day) {
            return Expanded(
              child: Center(
                child: Text(
                  day,
                  style: GoogleFonts.inter(
                    color: AppColors.darkMuted,
                    fontSize: ScreenSize.width(context, 0.03),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        SizedBox(height: ScreenSize.height(context, 0.015)),
        ...List.generate(rowCount, (rowIndex) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: ScreenSize.height(context, 0.012),
            ),
            child: Row(
              children: List.generate(7, (colIndex) {
                final cellIndex = rowIndex * 7 + colIndex;
                final dayNumber = cellIndex - leadingEmpty + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const Expanded(child: SizedBox.shrink());
                }

                final isSelected = dayNumber == selectedDay;
                final hasStory = daysWithStories.contains(dayNumber);
                final circleSize = ScreenSize.width(context, 0.115);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onSelectDay(dayNumber),
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: Container(
                        width: circleSize,
                        height: circleSize,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.activeTab
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$dayNumber',
                              style: GoogleFonts.inter(
                                color: isSelected
                                    ? AppColors.lightText
                                    : AppColors.darkText,
                                fontSize: ScreenSize.width(context, 0.036),
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                            if (hasStory) ...[
                              SizedBox(
                                height: ScreenSize.height(context, 0.003),
                              ),
                              Container(
                                width: ScreenSize.width(context, 0.014),
                                height: ScreenSize.width(context, 0.014),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.lightText
                                      : AppColors.calendarDot,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }
}

class SelectedDayStoryData {
  const SelectedDayStoryData({
    required this.title,
    required this.detailIcon,
    required this.detailText,
    required this.timeText,
    required this.onTap,
  });

  final String title;
  final IconData detailIcon;
  final String detailText;
  final String timeText;
  final VoidCallback onTap;
}

class SelectedDayStoryPanel extends StatelessWidget {
  const SelectedDayStoryPanel({
    required this.dateLabel,
    required this.stories,
    required this.onAddStory,
    super.key,
  });

  final String dateLabel;
  final List<SelectedDayStoryData> stories;
  final VoidCallback onAddStory;

  @override
  Widget build(BuildContext context) {
    final hasStory = stories.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(ScreenSize.width(context, 0.042)),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            dateLabel,
            style: GoogleFonts.inter(
              color: AppColors.lightMuted,
              fontSize: ScreenSize.width(context, 0.032),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: ScreenSize.height(context, 0.012)),
          if (hasStory)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: ScreenSize.height(context, 0.22),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: stories.length,
                separatorBuilder: (_, _) =>
                    SizedBox(height: ScreenSize.height(context, 0.01)),
                itemBuilder: (context, index) {
                  final story = stories[index];
                  return Material(
                    color: AppColors.row,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: story.onTap,
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: EdgeInsets.all(ScreenSize.width(context, 0.03)),
                        child: Row(
                          children: [
                            Container(
                              width: ScreenSize.width(context, 0.15),
                              height: ScreenSize.width(context, 0.13),
                              decoration: BoxDecoration(
                                gradient: AppColors.cityCloudsGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            SizedBox(width: ScreenSize.width(context, 0.035)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    story.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      color: AppColors.lightText,
                                      fontSize:
                                          ScreenSize.width(context, 0.036),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(
                                    height: ScreenSize.height(context, 0.004),
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        story.detailIcon,
                                        color: AppColors.lightMuted,
                                        size: ScreenSize.width(context, 0.035),
                                      ),
                                      SizedBox(
                                        width: ScreenSize.width(context, 0.012),
                                      ),
                                      Expanded(
                                        child: Text(
                                          story.detailText,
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
                                    story.timeText,
                                    style: GoogleFonts.inter(
                                      color: AppColors.lightMuted,
                                      fontSize:
                                          ScreenSize.width(context, 0.028),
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
                  );
                },
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: ScreenSize.height(context, 0.022),
              ),
              decoration: BoxDecoration(
                color: AppColors.row,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                'No story recorded on this day',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: AppColors.lightMuted,
                  fontSize: ScreenSize.width(context, 0.033),
                ),
              ),
            ),
          SizedBox(height: ScreenSize.height(context, 0.014)),
          SizedBox(
            width: double.infinity,
            height: ScreenSize.height(context, 0.055),
            child: Material(
              color: AppColors.editButton,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: hasStory ? stories.first.onTap : onAddStory,
                borderRadius: BorderRadius.circular(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      hasStory ? Icons.edit_outlined : Icons.add,
                      color: AppColors.lightButtonText,
                      size: ScreenSize.width(context, 0.042),
                    ),
                    SizedBox(width: ScreenSize.width(context, 0.018)),
                    Text(
                      hasStory ? 'Edit' : 'Add story',
                      style: GoogleFonts.inter(
                        color: AppColors.lightButtonText,
                        fontSize: ScreenSize.width(context, 0.035),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CalendarBottomNavBar extends StatelessWidget {
  const CalendarBottomNavBar({
    required this.onTapHome,
    required this.onTapCanvas,
    required this.onTapSettings,
    super.key,
  });

  final VoidCallback onTapHome;
  final VoidCallback onTapCanvas;
  final VoidCallback onTapSettings;

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.edit_outlined, 'Canvas'),
    (Icons.calendar_month_outlined, 'Spots On'),
    (Icons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        ScreenSize.width(context, 0.025),
        ScreenSize.height(context, 0.012),
        ScreenSize.width(context, 0.025),
        ScreenSize.height(context, 0.01),
      ),
      decoration: BoxDecoration(
        color: AppColors.navigationBar,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: Row(
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final isSelected = index == 2;

          return Expanded(
            child: InkWell(
              onTap: () {
                switch (index) {
                  case 0:
                    onTapHome();
                  case 1:
                    onTapCanvas();
                  case 3:
                    onTapSettings();
                }
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: ScreenSize.height(context, 0.008),
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.homeTile2.withValues(alpha: 0.6)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.$1,
                      color: AppColors.darkText,
                      size: ScreenSize.width(context, 0.05),
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.003)),
                    Text(
                      item.$2,
                      style: GoogleFonts.inter(
                        color: AppColors.darkText,
                        fontSize: ScreenSize.width(context, 0.025),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
