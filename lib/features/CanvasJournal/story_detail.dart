import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/journal_entry.dart';
import '../../data/local/local_journal_store.dart';
import 'widgets/media_preview_dialog.dart';
import 'widgets/story_detail_widgets.dart';

class StoryDetailScreen extends StatefulWidget {
  const StoryDetailScreen({
    required this.journalStore,
    required this.entry,
    this.media = const [],
    super.key,
  });

  final LocalJournalStore journalStore;
  final JournalEntry entry;
  final List<JournalMedia> media;

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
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

  final AudioPlayer _audioPlayer = AudioPlayer();

  late JournalEntry _entry;
  bool _isPlayingAudio = false;
  bool _hasChanges = false;
  Duration? _audioDuration;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
    _audioPlayer.onDurationChanged.listen((duration) {
      if (!mounted) return;
      setState(() => _audioDuration = duration);
    });
    _audioPlayer.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() => _isPlayingAudio = false);
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String get _formattedDate {
    final date = _entry.createdAt;
    final month = _shortMonths[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    return '$month $day, ${date.year}';
  }

  String get _formattedAudioDuration {
    final d = _audioDuration;
    if (d == null) return '0:00';
    final minutes = d.inMinutes;
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  (IconData, String) get _mediaSummary {
    final photos = widget.media.where((m) => m.type == 'photo').length;
    if (photos > 0) {
      return (
        Icons.image_outlined,
        '$photos ${photos == 1 ? 'photo' : 'photos'}',
      );
    }

    final videos = widget.media.where((m) => m.type == 'video').length;
    if (videos > 0) {
      return (
        Icons.videocam_outlined,
        '$videos ${videos == 1 ? 'video' : 'videos'}',
      );
    }

    final audio = widget.media.where((m) => m.type == 'audio').length;
    if (audio > 0) {
      return (
        Icons.mic_none_outlined,
        '$audio ${audio == 1 ? 'voice note' : 'voice notes'}',
      );
    }

    return (Icons.notes_rounded, 'Story');
  }

  JournalMedia? get _firstAudio =>
      widget.media.where((m) => m.type == 'audio').firstOrNull;

  List<JournalMedia> get _visualMedia => widget.media
      .where((m) => m.type == 'photo' || m.type == 'video')
      .toList();

  Future<void> _toggleAudio() async {
    final audio = _firstAudio;
    if (audio == null || !File(audio.filePath).existsSync()) return;

    if (_isPlayingAudio) {
      await _audioPlayer.pause();
      if (!mounted) return;
      setState(() => _isPlayingAudio = false);
    } else {
      await _audioPlayer.play(DeviceFileSource(audio.filePath));
      if (!mounted) return;
      setState(() => _isPlayingAudio = true);
    }
  }

  Future<void> _editStory() async {
    final titleController = TextEditingController(text: _entry.title);
    final bodyController = TextEditingController(text: _entry.body);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(
          'Edit story',
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.lightText,
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              style: GoogleFonts.inter(color: AppColors.lightBody),
              decoration: InputDecoration(
                hintText: 'Dream title',
                hintStyle: GoogleFonts.inter(color: AppColors.placeholder),
                filled: true,
                fillColor: AppColors.field,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            SizedBox(height: ScreenSize.height(context, 0.012)),
            TextField(
              controller: bodyController,
              maxLines: 5,
              style: GoogleFonts.inter(color: AppColors.lightBody),
              decoration: InputDecoration(
                hintText: 'What happened in your dream?',
                hintStyle: GoogleFonts.inter(color: AppColors.placeholder),
                filled: true,
                fillColor: AppColors.field,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved != true) return;
    final nextTitle = titleController.text.trim();
    final nextBody = bodyController.text.trim();
    if (nextTitle.isEmpty && nextBody.isEmpty) return;

    final updated = JournalEntry(
      id: _entry.id,
      title: nextTitle.isEmpty ? 'Untitled dream' : nextTitle,
      body: nextBody,
      mode: _entry.mode,
      createdAt: _entry.createdAt,
      canvasId: _entry.canvasId,
      x: _entry.x,
      y: _entry.y,
      width: _entry.width,
      height: _entry.height,
      rotation: _entry.rotation,
      zIndex: _entry.zIndex,
    );

    await widget.journalStore.saveEntry(updated);
    if (!mounted) return;
    setState(() {
      _entry = updated;
      _hasChanges = true;
    });
  }

  Future<void> _showMoreOptions() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: ScreenSize.height(context, 0.015),
          ),
          child: ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.primary),
            title: Text(
              'Delete story',
              style: GoogleFonts.inter(
                color: AppColors.lightText,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () => Navigator.of(context).pop('delete'),
          ),
        ),
      ),
    );

    if (action != 'delete' || !mounted) return;
    await _audioPlayer.stop();
    await widget.journalStore.deleteEntry(_entry.id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final mediaSummary = _mediaSummary;
    final visualMedia = _visualMedia;

    return Scaffold(
      backgroundColor: AppColors.panel,
      body: Column(
        children: [
          StoryDetailHero(
            onBackTap: () => Navigator.of(context).pop(_hasChanges),
            onMoreTap: _showMoreOptions,
          ),
          Expanded(
            child: Transform.translate(
              offset: Offset(0, -ScreenSize.height(context, 0.025)),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  ScreenSize.width(context, 0.06),
                  ScreenSize.height(context, 0.028),
                  ScreenSize.width(context, 0.06),
                  ScreenSize.height(context, 0.02),
                ),
                decoration: const BoxDecoration(
                  color: AppColors.panel,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StoryMetaRow(
                      dateLabel: _formattedDate,
                      mediaIcon: mediaSummary.$1,
                      mediaLabel: mediaSummary.$2,
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.02)),
                    Text(
                      _entry.title,
                      style: GoogleFonts.cormorantGaramond(
                        color: AppColors.lightText,
                        fontSize: ScreenSize.width(context, 0.075),
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.014)),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _entry.body.isEmpty
                                  ? 'No story details added yet.'
                                  : _entry.body,
                              style: GoogleFonts.inter(
                                color: AppColors.lightBody,
                                fontSize: ScreenSize.width(context, 0.036),
                                height: 1.6,
                              ),
                            ),
                            if (visualMedia.isNotEmpty) ...[
                              SizedBox(
                                height: ScreenSize.height(context, 0.022),
                              ),
                              SizedBox(
                                height: ScreenSize.height(context, 0.11),
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: visualMedia.length,
                                  separatorBuilder: (_, _) => SizedBox(
                                    width: ScreenSize.width(context, 0.025),
                                  ),
                                  itemBuilder: (context, index) {
                                    final item = visualMedia[index];
                                    final exists =
                                        File(item.filePath).existsSync();
                                    return GestureDetector(
                                      onTap: () {
                                        if (!exists) return;
                                        if (item.type == 'photo') {
                                          MediaPreviewDialog.showPhoto(
                                            context,
                                            item.filePath,
                                          );
                                        } else {
                                          MediaPreviewDialog.showVideo(
                                            context,
                                            item.filePath,
                                          );
                                        }
                                      },
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(14),
                                        child: Container(
                                          width:
                                              ScreenSize.width(context, 0.24),
                                          decoration: const BoxDecoration(
                                            gradient:
                                                AppColors.cityCloudsGradient,
                                          ),
                                          child: item.type == 'photo' && exists
                                              ? Image.file(
                                                  File(item.filePath),
                                                  fit: BoxFit.cover,
                                                )
                                              : Center(
                                                  child: Icon(
                                                    item.type == 'video'
                                                        ? Icons
                                                            .play_circle_filled
                                                        : Icons.image_outlined,
                                                    color: AppColors.white,
                                                    size: ScreenSize.width(
                                                      context,
                                                      0.08,
                                                    ),
                                                  ),
                                                ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                            if (_firstAudio != null) ...[
                              SizedBox(
                                height: ScreenSize.height(context, 0.024),
                              ),
                              StoryAudioPlayerCard(
                                isPlaying: _isPlayingAudio,
                                durationLabel: _formattedAudioDuration,
                                onTogglePlay: _toggleAudio,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.016)),
                    SafeArea(
                      top: false,
                      child: EditStoryButton(onPressed: _editStory),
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
