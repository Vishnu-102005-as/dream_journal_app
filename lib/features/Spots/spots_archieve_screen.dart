import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/journal_entry.dart';
import '../../data/local/local_journal_store.dart';
import '../CanvasJournal/story_detail.dart';
import 'add_story_screen.dart';
import 'widgets/spots_archieve_widgets.dart';

class SpotsArchieveScreen extends StatefulWidget {
  const SpotsArchieveScreen({
    required this.journalStore,
    required this.onSelectCanvas,
    this.onOpenSettings,
    super.key,
  });

  final LocalJournalStore journalStore;
  final VoidCallback onSelectCanvas;
  final VoidCallback? onOpenSettings;

  @override
  State<SpotsArchieveScreen> createState() => _SpotsArchieveScreenState();
}

class _SpotsArchieveScreenState extends State<SpotsArchieveScreen> {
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
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  static const _gradients = [
    AppColors.violetOceanGradient,
    AppColors.cityCloudsGradient,
    AppColors.quietGardenGradient,
  ];

  late DateTime _selectedMonth;
  bool _isLoading = true;
  List<_SpotsEntryItem> _allEntries = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final entries = await widget.journalStore.getEntriesForMode('spots');
    final items = await Future.wait(
      entries.map((entry) async {
        final media = await widget.journalStore.getMediaForEntry(entry.id);
        return _SpotsEntryItem(entry: entry, media: media);
      }),
    );

    if (!mounted) return;
    setState(() {
      _allEntries = items;
      _isLoading = false;
    });
  }

  List<_SpotsEntryItem> get _filteredEntries {
    return _allEntries.where((item) {
      final date = item.entry.createdAt;
      return date.year == _selectedMonth.year &&
          date.month == _selectedMonth.month;
    }).toList();
  }

  String get _monthLabel =>
      '${_fullMonths[_selectedMonth.month - 1]} ${_selectedMonth.year}';

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
  }

  String _formatDateLabel(DateTime date) {
    final month = _shortMonths[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    return '$month $day';
  }

  String _formatTime(DateTime date) {
    final hour24 = date.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  (IconData, String) _formatDetail(_SpotsEntryItem item) {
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

  Future<void> _addStory() async {
    final now = DateTime.now();
    final initialDate = DateTime(
      _selectedMonth.year,
      _selectedMonth.month,
      now.day.clamp(1, 28),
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

  Future<void> _openStoryDetail(_SpotsEntryItem item) async {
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

  @override
  Widget build(BuildContext context) {
    final entries = _filteredEntries;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.darkBackgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              ScreenSize.width(context, 0.045),
              ScreenSize.height(context, 0.015),
              ScreenSize.width(context, 0.045),
              ScreenSize.height(context, 0.02),
            ),
            child: Column(
              children: [
                SpotsHeader(onSettingsTap: widget.onOpenSettings ?? () {}),
                SizedBox(height: ScreenSize.height(context, 0.02)),
                SpotsModeSlider(onSelectCanvas: widget.onSelectCanvas),
                SizedBox(height: ScreenSize.height(context, 0.022)),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      ScreenSize.width(context, 0.04),
                      ScreenSize.height(context, 0.018),
                      ScreenSize.width(context, 0.04),
                      ScreenSize.height(context, 0.02),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        SpotsMonthSelector(
                          monthLabel: _monthLabel,
                          onPreviousMonth: _previousMonth,
                          onNextMonth: _nextMonth,
                        ),
                        SizedBox(height: ScreenSize.height(context, 0.02)),
                        Expanded(
                          child: _isLoading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.primary,
                                  ),
                                )
                              : entries.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No dreams recorded for $_monthLabel',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: AppColors.lightMuted,
                                          fontSize: ScreenSize.width(
                                            context,
                                            0.034,
                                          ),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      itemCount: entries.length,
                                      itemBuilder: (context, index) {
                                        final item = entries[index];
                                        final detail = _formatDetail(item);
                                        return SpotsTimelineEntryTile(
                                          dateLabel: _formatDateLabel(
                                            item.entry.createdAt,
                                          ),
                                          title: item.entry.title,
                                          detailIcon: detail.$1,
                                          detailText: detail.$2,
                                          timeText: _formatTime(
                                            item.entry.createdAt,
                                          ),
                                          gradient: _gradients[
                                              index % _gradients.length],
                                          isLast: index == entries.length - 1,
                                          onTap: () => _openStoryDetail(item),
                                        );
                                      },
                                    ),
                        ),
                        SizedBox(height: ScreenSize.height(context, 0.012)),
                        SpotsAddStoryButton(onPressed: _addStory),
                      ],
                    ),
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

class _SpotsEntryItem {
  const _SpotsEntryItem({
    required this.entry,
    required this.media,
  });

  final JournalEntry entry;
  final List<JournalMedia> media;
}
