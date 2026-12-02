import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/journal_entry.dart';
import '../../data/local/local_journal_store.dart';
import 'widgets/add_story_widgets.dart';

class AddStoryScreen extends StatefulWidget {
  const AddStoryScreen({
    required this.journalStore,
    this.initialDate,
    super.key,
  });

  final LocalJournalStore journalStore;
  final DateTime? initialDate;

  @override
  State<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends State<AddStoryScreen> {
  static const _uuid = Uuid();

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

  late DateTime _selectedDate;
  String? _selectedMediaType;
  final TextEditingController _storyController = TextEditingController();
  int _characterCount = 0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _storyController.addListener(() {
      setState(() {
        _characterCount = _storyController.text.length;
      });
    });
  }

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  String get _formattedDate {
    final month = _shortMonths[_selectedDate.month - 1];
    final day = _selectedDate.day.toString().padLeft(2, '0');
    return '$month $day, ${_selectedDate.year}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;

    final now = DateTime.now();
    setState(() {
      _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        now.hour,
        now.minute,
      );
    });
  }

  void _toggleMediaType(String type) {
    setState(() {
      _selectedMediaType = _selectedMediaType == type ? null : type;
    });
  }

  String _deriveTitle(String body) {
    final firstLine = body.split('\n').first.trim();
    if (firstLine.isEmpty) {
      return _selectedMediaType != null
          ? '${_selectedMediaType![0].toUpperCase()}${_selectedMediaType!.substring(1)} dream'
          : 'Untitled dream';
    }
    if (firstLine.length <= 40) return firstLine;
    return '${firstLine.substring(0, 37)}...';
  }

  Future<void> _saveStory() async {
    if (_isSaving) return;
    final body = _storyController.text.trim();
    if (body.isEmpty && _selectedMediaType == null) {
      Navigator.of(context).pop(false);
      return;
    }

    setState(() => _isSaving = true);

    final entry = JournalEntry(
      id: _uuid.v4(),
      title: _deriveTitle(body),
      body: body,
      mode: 'spots',
      createdAt: _selectedDate,
    );

    await widget.journalStore.saveEntry(entry);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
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
                AddStoryHeader(
                  onBackTap: () => Navigator.of(context).pop(false),
                ),
                SizedBox(height: ScreenSize.height(context, 0.02)),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      ScreenSize.width(context, 0.045),
                      ScreenSize.height(context, 0.024),
                      ScreenSize.width(context, 0.045),
                      ScreenSize.height(context, 0.022),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                StoryDatePickerField(
                                  dateLabel: _formattedDate,
                                  onTap: _pickDate,
                                ),
                                SizedBox(
                                  height: ScreenSize.height(context, 0.024),
                                ),
                                StoryMediaSelector(
                                  selectedType: _selectedMediaType,
                                  onSelectType: _toggleMediaType,
                                ),
                                SizedBox(
                                  height: ScreenSize.height(context, 0.024),
                                ),
                                StoryTextField(
                                  controller: _storyController,
                                  characterCount: _characterCount,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: ScreenSize.height(context, 0.016)),
                        SaveStoryButton(onPressed: _saveStory),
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
