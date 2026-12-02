import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/journal_entry.dart';
import '../../data/local/local_journal_store.dart';
import '../CanvasJournal/story_detail.dart';
import 'add_story_screen.dart';
import 'widgets/calender_view_spots_widgets.dart';

class CalenderViewSpotsScreen extends StatefulWidget {
  const CalenderViewSpotsScreen({
    required this.journalStore,
    required this.onTapHome,
    required this.onTapCanvas,
    this.onOpenSettings,
    super.key,
  });

  final LocalJournalStore journalStore;
  final VoidCallback onTapHome;
  final VoidCallback onTapCanvas;
  final VoidCallback? onOpenSettings;

  @override
  State<CalenderViewSpotsScreen> createState() =>
      _CalenderViewSpotsScreenState();
}

class _CalenderViewSpotsScreenState extends State<CalenderViewSpotsScreen> {
  static const _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  late DateTime _focusedMonth;
  late int _selectedDay;
  bool _isLoading = true;
  List<_CalendarStoryItem> _allEntries = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month);
    _selectedDay = now.day;
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final entries = await widget.journalStore.getEntriesForMode('spots');
    final items = await Future.wait(
      entries.map((entry) async {
        final media = await widget.journalStore.getMediaForEntry(entry.id);
        return _CalendarStoryItem(entry: entry, media: media);
      }),
    );

    if (!mounted) return;
    setState(() {
      _allEntries = items;
      _isLoading = false;
    });
  }

  List<_CalendarStoryItem> get _monthEntries {
    return _allEntries.where((item) {
      final d = item.entry.createdAt;
      return d.year == _focusedMonth.year && d.month == _focusedMonth.month;
    }).toList();
  }

  Set<int> get _daysWithStories {
    return _monthEntries.map((item) => item.entry.createdAt.day).toSet();
  }

  _CalendarStoryItem? get _selectedDayStory {
    for (final item in _monthEntries) {
      if (item.entry.createdAt.day == _selectedDay) {
        return item;
      }
    }
    return null;
  }

  String get _monthLabel =>
      '${_fullMonths[_focusedMonth.month - 1]} ${_focusedMonth.year}';

  String get _selectedDateLabel {
    final month = _shortMonths[_focusedMonth.month - 1];
    final day = _selectedDay.toString().padLeft(2, '0');
    return '$month $day, ${_focusedMonth.year}';
  }

  void _changeMonth(int delta) {
    final nextMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
    final daysInNextMonth =
        DateTime(nextMonth.year, nextMonth.month + 1, 0).day;
    setState(() {
      _focusedMonth = nextMonth;
      _selectedDay = _selectedDay.clamp(1, daysInNextMonth);
    });
  }

  String _formatTime(DateTime date) {
    final hour24 = date.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  (IconData, String) _formatDetail(_CalendarStoryItem item) {
    final photos = item.media.where((m) => m.type == 'photo').length;
    if (photos > 0) {
      return (
        Icons.image_outlined,
        '$photos ${photos == 1 ? 'photo' : 'photos'}',
      );
    }

    final videos = item.media.where((m) => m.type == 'video').length;
    if (videos > 0) {
      return (
        Icons.videocam_outlined,
        '$videos ${videos == 1 ? 'video' : 'videos'}',
      );
    }

    final audio = item.media.where((m) => m.type == 'audio').length;
    if (audio > 0) {
      return (
        Icons.mic_none_outlined,
        '$audio ${audio == 1 ? 'voice note' : 'voice notes'}',
      );
    }

    final body = item.entry.body.trim();
    return (
      Icons.notes_rounded,
      body.isEmpty ? 'Story note' : body,
    );
  }

  Future<void> _openStory(_CalendarStoryItem item) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => StoryDetailScreen(
          journalStore: widget.journalStore,
          entry: item.entry,
          media: item.media,
        ),
      ),
    );

    if (changed == true) {
      await _loadEntries();
    }
  }

  Future<void> _addStoryForSelectedDay() async {
    final now = DateTime.now();
    final initialDate = DateTime(
      _focusedMonth.year,
      _focusedMonth.month,
      _selectedDay,
      now.hour,
      now.minute,
    );

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddStoryScreen(
          journalStore: widget.journalStore,
          initialDate: initialDate,
        ),
      ),
    );

    if (saved == true) {
      await _loadEntries();
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = _selectedDayStory;
    final detail = story != null ? _formatDetail(story) : null;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.darkBackgroundGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: ScreenSize.width(context, 0.045),
                  ),
                  child: Column(
                    children: [
                      SizedBox(height: ScreenSize.height(context, 0.01)),
                      CalendarMonthHeader(
                        monthLabel: _monthLabel,
                        onPreviousMonth: () => _changeMonth(-1),
                        onNextMonth: () => _changeMonth(1),
                        onSettingsTap: widget.onOpenSettings ?? () {},
                      ),
                      SizedBox(height: ScreenSize.height(context, 0.018)),
                      CalendarMonthGrid(
                        focusedMonth: _focusedMonth,
                        selectedDay: _selectedDay,
                        daysWithStories: _daysWithStories,
                        onSelectDay: (day) {
                          setState(() => _selectedDay = day);
                        },
                      ),
                      const Spacer(),
                      _isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(
                                color: AppColors.activeTab,
                              ),
                            )
                          : SelectedDayStoryPanel(
                              dateLabel: _selectedDateLabel,
                              title: story?.entry.title,
                              detailIcon: detail?.$1,
                              detailText: detail?.$2,
                              timeText: story != null
                                  ? _formatTime(story.entry.createdAt)
                                  : null,
                              hasStory: story != null,
                              onOpenStory: () {
                                if (story != null) _openStory(story);
                              },
                              onEditOrAdd: () {
                                if (story != null) {
                                  _openStory(story);
                                } else {
                                  _addStoryForSelectedDay();
                                }
                              },
                            ),
                      SizedBox(height: ScreenSize.height(context, 0.02)),
                    ],
                  ),
                ),
              ),
              CalendarBottomNavBar(
                onTapHome: widget.onTapHome,
                onTapCanvas: widget.onTapCanvas,
                onTapSettings: widget.onOpenSettings ?? () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarStoryItem {
  const _CalendarStoryItem({
    required this.entry,
    required this.media,
  });

  final JournalEntry entry;
  final List<JournalMedia> media;
}
