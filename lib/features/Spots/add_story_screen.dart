import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/journal_entry.dart';
import '../../data/local/local_journal_store.dart';
import '../CanvasJournal/canvas_voice_screen.dart';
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

  final ImagePicker _picker = ImagePicker();
  final TextEditingController _storyController = TextEditingController();
  final List<_PendingMedia> _pendingMedia = [];

  late DateTime _selectedDate;
  String? _selectedMediaType;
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

  Future<void> _handleMediaSelect(String type) async {
    setState(() => _selectedMediaType = type);

    switch (type) {
      case 'photo':
        final picked = await _picker.pickImage(source: ImageSource.gallery);
        if (picked != null && mounted) {
          setState(() {
            _pendingMedia.add(
              _PendingMedia(
                type: 'photo',
                path: picked.path,
                label: picked.name,
              ),
            );
          });
        }
      case 'video':
        final picked = await _picker.pickVideo(source: ImageSource.gallery);
        if (picked != null && mounted) {
          setState(() {
            _pendingMedia.add(
              _PendingMedia(
                type: 'video',
                path: picked.path,
                label: picked.name,
              ),
            );
          });
        }
      case 'voice':
        final result = await Navigator.of(context).push<VoiceRecordingResult>(
          MaterialPageRoute<VoiceRecordingResult>(
            builder: (_) => const CanvasVoiceScreen(),
          ),
        );
        if (result != null && mounted) {
          final mins = result.duration.inMinutes;
          final secs =
              (result.duration.inSeconds % 60).toString().padLeft(2, '0');
          setState(() {
            _pendingMedia.add(
              _PendingMedia(
                type: 'audio',
                path: result.filePath,
                label: 'Voice ($mins:$secs)',
                deleteTempAfterImport: true,
              ),
            );
          });
        }
      case 'text':
        break;
    }
  }

  String _deriveTitle(String body) {
    final firstLine = body.split('\n').first.trim();
    if (firstLine.isEmpty) {
      if (_pendingMedia.isNotEmpty) {
        final type = _pendingMedia.first.type;
        return '${type[0].toUpperCase()}${type.substring(1)} dream';
      }
      return 'Untitled dream';
    }
    if (firstLine.length <= 40) return firstLine;
    return '${firstLine.substring(0, 37)}...';
  }

  Future<void> _saveStory() async {
    if (_isSaving) return;
    final body = _storyController.text.trim();
    if (body.isEmpty && _pendingMedia.isEmpty) {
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

    for (final media in _pendingMedia) {
      await widget.journalStore.importMedia(
        entryId: entry.id,
        sourcePath: media.path,
        type: media.type,
      );
      if (media.deleteTempAfterImport && File(media.path).existsSync()) {
        await File(media.path).delete();
      }
    }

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
                                  onSelectType: _handleMediaSelect,
                                ),
                                if (_pendingMedia.isNotEmpty) ...[
                                  SizedBox(
                                    height: ScreenSize.height(context, 0.012),
                                  ),
                                  Wrap(
                                    spacing: ScreenSize.width(context, 0.02),
                                    runSpacing:
                                        ScreenSize.height(context, 0.008),
                                    children: List.generate(
                                      _pendingMedia.length,
                                      (index) {
                                        final item = _pendingMedia[index];
                                        return Chip(
                                          backgroundColor: AppColors.row,
                                          label: Text(
                                            item.label,
                                            style: GoogleFonts.inter(
                                              color: AppColors.lightText,
                                              fontSize: ScreenSize.width(
                                                context,
                                                0.028,
                                              ),
                                            ),
                                          ),
                                          deleteIcon: const Icon(
                                            Icons.close,
                                            size: 16,
                                          ),
                                          onDeleted: () {
                                            setState(() {
                                              _pendingMedia.removeAt(index);
                                            });
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ],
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

class _PendingMedia {
  const _PendingMedia({
    required this.type,
    required this.path,
    required this.label,
    this.deleteTempAfterImport = false,
  });

  final String type;
  final String path;
  final String label;
  final bool deleteTempAfterImport;
}
