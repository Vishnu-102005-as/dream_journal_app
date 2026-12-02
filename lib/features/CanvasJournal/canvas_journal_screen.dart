import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/journal_entry.dart';
import '../../data/local/local_journal_store.dart';
import 'addto_canvas_popup.dart';
import 'canvas_voice_screen.dart';
import 'widgets/canvas_background.dart';
import 'widgets/canvas_bottom_bar.dart';
import 'widgets/canvas_header.dart';
import 'widgets/canvas_items.dart';

class CanvasJournalScreen extends StatefulWidget {
  const CanvasJournalScreen({
    required this.journalStore,
    this.canvasId,
    this.canvasTitle,
    this.onOpenSettings,
    this.onBack,
    super.key,
  });

  final LocalJournalStore journalStore;
  final String? canvasId;
  final String? canvasTitle;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onBack;

  @override
  State<CanvasJournalScreen> createState() => _CanvasJournalScreenState();
}

class _CanvasJournalScreenState extends State<CanvasJournalScreen> {
  static const _uuid = Uuid();

  bool _isLoading = true;
  List<_CanvasItemData> _items = [];

  @override
  void initState() {
    super.initState();
    _loadCanvasItems();
  }

  Future<void> _loadCanvasItems() async {
    final entries = widget.canvasId != null
        ? await widget.journalStore.getEntriesForCanvas(widget.canvasId!)
        : await widget.journalStore.getEntriesForMode('canvas');
    final loaded = await Future.wait(
      entries.map((entry) async {
        final media = await widget.journalStore.getMediaForEntry(entry.id);
        return _CanvasItemData(entry: entry, media: media);
      }),
    );

    loaded.sort((a, b) => a.entry.zIndex.compareTo(b.entry.zIndex));

    if (!mounted) return;
    setState(() {
      _items = loaded;
      _isLoading = false;
    });
  }

  Future<void> _addTextNote() async {
    final text = await _showTextEditorDialog(
      title: 'New Dream Note',
      initialText: '',
    );
    if (text == null || text.trim().isEmpty) return;

    final size = MediaQuery.sizeOf(context);
    final index = _items.length;
    final entry = JournalEntry(
      id: _uuid.v4(),
      title: 'text',
      body: text.trim(),
      mode: 'canvas',
      createdAt: DateTime.now(),
      canvasId: widget.canvasId,
      x: (size.width * 0.12) + ((index % 2) * size.width * 0.28),
      y: (size.height * 0.06) + ((index * size.height * 0.14) % (size.height * 0.45)),
      width: size.width * 0.42,
      height: size.height * 0.16,
      rotation: index.isEven ? -0.05 : 0.04,
      zIndex: index,
    );

    await widget.journalStore.saveEntry(entry);
    await _loadCanvasItems();
  }

  Future<void> _addMediaPlaceholder(String kind) async {
    final size = MediaQuery.sizeOf(context);
    final index = _items.length;

    final double width;
    final double height;
    switch (kind) {
      case 'photo':
        width = size.width * 0.36;
        height = size.height * 0.21;
      case 'video':
        width = size.width * 0.4;
        height = size.height * 0.16;
      default:
        width = size.width * 0.42;
        height = size.height * 0.065;
    }

    final entry = JournalEntry(
      id: _uuid.v4(),
      title: kind,
      body: '',
      mode: 'canvas',
      createdAt: DateTime.now(),
      canvasId: widget.canvasId,
      x: (size.width * 0.08) + ((index % 2) * size.width * 0.4),
      y: (size.height * 0.04) + ((index * size.height * 0.15) % (size.height * 0.48)),
      width: width,
      height: height,
      rotation: index.isEven ? -0.05 : 0.04,
      zIndex: index,
    );

    await widget.journalStore.saveEntry(entry);
    await _loadCanvasItems();
  }

  Future<void> _addVoiceNote() async {
    final duration = await Navigator.of(context).push<Duration>(
      MaterialPageRoute<Duration>(
        builder: (_) => const CanvasVoiceScreen(),
      ),
    );
    if (duration == null || !mounted) return;

    final size = MediaQuery.sizeOf(context);
    final index = _items.length;
    final minutes = duration.inMinutes;
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    final entry = JournalEntry(
      id: _uuid.v4(),
      title: 'voice',
      body: '$minutes:$seconds',
      mode: 'canvas',
      createdAt: DateTime.now(),
      canvasId: widget.canvasId,
      x: (size.width * 0.08) + ((index % 2) * size.width * 0.4),
      y: (size.height * 0.04) +
          ((index * size.height * 0.15) % (size.height * 0.48)),
      width: size.width * 0.42,
      height: size.height * 0.065,
      rotation: index.isEven ? -0.05 : 0.04,
      zIndex: index,
    );

    await widget.journalStore.saveEntry(entry);
    await _loadCanvasItems();
  }

  Future<void> _editTextNote(_CanvasItemData item) async {
    final updated = await _showTextEditorDialog(
      title: 'Edit Dream Note',
      initialText: item.entry.body,
    );
    if (updated == null || updated.trim().isEmpty) return;

    final updatedEntry = _copyEntry(item.entry, body: updated.trim());
    await widget.journalStore.saveEntry(updatedEntry);
    await _loadCanvasItems();
  }

  Future<void> _confirmDelete(_CanvasItemData item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(
          'Remove item?',
          style: GoogleFonts.inter(
            color: AppColors.lightText,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'This will remove the item from your canvas.',
          style: GoogleFonts.inter(color: AppColors.lightBody),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await widget.journalStore.deleteEntry(item.entry.id);
    await _loadCanvasItems();
  }

  Future<String?> _showTextEditorDialog({
    required String title,
    required String initialText,
  }) {
    final controller = TextEditingController(text: initialText);

    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(
          title,
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.lightText,
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 4,
          autofocus: true,
          style: GoogleFonts.inter(color: AppColors.lightBody),
          decoration: InputDecoration(
            hintText: 'Write your dream...',
            hintStyle: GoogleFonts.inter(color: AppColors.placeholder),
            filled: true,
            fillColor: AppColors.field,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _updatePosition(int index, DragUpdateDetails details) {
    setState(() {
      final current = _items[index];
      _items[index] = _CanvasItemData(
        entry: _copyEntry(
          current.entry,
          x: (current.entry.x + details.delta.dx).clamp(0.0, 600.0),
          y: (current.entry.y + details.delta.dy).clamp(0.0, 900.0),
        ),
        media: current.media,
      );
    });
  }

  Future<void> _persistPosition(int index) async {
    await widget.journalStore.saveEntry(_items[index].entry);
  }

  JournalEntry _copyEntry(
    JournalEntry entry, {
    String? body,
    double? x,
    double? y,
  }) {
    return JournalEntry(
      id: entry.id,
      title: entry.title,
      body: body ?? entry.body,
      mode: entry.mode,
      createdAt: entry.createdAt,
      canvasId: entry.canvasId,
      x: x ?? entry.x,
      y: y ?? entry.y,
      width: entry.width,
      height: entry.height,
      rotation: entry.rotation,
      zIndex: entry.zIndex,
    );
  }

  Widget _buildCanvasItem(_CanvasItemData item) {
    final entry = item.entry;
    final media = item.media;

    if (media.any((m) => m.type == 'photo') || entry.title == 'photo') {
      final photo = media.where((m) => m.type == 'photo').firstOrNull;
      return CanvasPhotoCard(
        width: entry.width,
        height: entry.height,
        imagePath: photo?.filePath,
        rotation: entry.rotation,
        onLongPress: () => _confirmDelete(item),
      );
    }

    if (media.any((m) => m.type == 'video') || entry.title == 'video') {
      return CanvasVideoCard(
        width: entry.width,
        height: entry.height,
        rotation: entry.rotation,
        onLongPress: () => _confirmDelete(item),
      );
    }

    if (media.any((m) => m.type == 'audio') || entry.title == 'voice') {
      return CanvasVoiceNoteCard(
        width: entry.width,
        durationLabel: entry.body.isNotEmpty ? entry.body : '0:00',
        rotation: entry.rotation,
        onLongPress: () => _confirmDelete(item),
      );
    }

    return CanvasTextNoteCard(
      text: entry.body.isEmpty ? entry.title : entry.body,
      width: entry.width,
      height: entry.height,
      rotation: entry.rotation,
      onTap: () => _editTextNote(item),
      onLongPress: () => _confirmDelete(item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final centers = _items
        .map(
          (item) => Offset(
            item.entry.x + item.entry.width / 2,
            item.entry.y + item.entry.height / 2,
          ),
        )
        .toList();

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: CanvasBackground(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    CanvasHeader(
                      title: widget.canvasTitle ?? 'Canvas Journal',
                      onBackTap: widget.onBack,
                      onSettingsTap: widget.onOpenSettings ?? () {},
                    ),
                    Expanded(
                      child: _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.activeTab,
                              ),
                            )
                          : _items.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: ScreenSize.width(context, 0.1),
                                    ),
                                    child: Text(
                                      'Tap + or choose a tool below to pin a dream onto your canvas.',
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        color: AppColors.darkMuted,
                                        fontSize:
                                            ScreenSize.width(context, 0.035),
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                )
                              : Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Positioned.fill(
                                      child: CanvasConnectorLines(
                                        centers: centers,
                                      ),
                                    ),
                                    ...List.generate(_items.length, (index) {
                                      final item = _items[index];
                                      return Positioned(
                                        left: item.entry.x,
                                        top: item.entry.y,
                                        child: GestureDetector(
                                          onPanUpdate: (details) =>
                                              _updatePosition(index, details),
                                          onPanEnd: (_) =>
                                              _persistPosition(index),
                                          child: _buildCanvasItem(item),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          CanvasBottomBar(
            onAddPhoto: () => _addMediaPlaceholder('photo'),
            onAddVideo: () => _addMediaPlaceholder('video'),
            onAddVoice: _addVoiceNote,
            onAddText: _addTextNote,
            onQuickAdd: () => AddToCanvasPopup.show(
              context,
              onSelectPhoto: () => _addMediaPlaceholder('photo'),
              onSelectVideo: () => _addMediaPlaceholder('video'),
              onSelectVoice: _addVoiceNote,
              onSelectText: _addTextNote,
            ),
          ),
        ],
      ),
    );
  }
}

class _CanvasItemData {
  const _CanvasItemData({
    required this.entry,
    required this.media,
  });

  final JournalEntry entry;
  final List<JournalMedia> media;
}
