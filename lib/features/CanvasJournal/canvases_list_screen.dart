import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/journal_entry.dart';
import '../../data/local/local_journal_store.dart';
import 'canvas_journal_screen.dart';
import 'widgets/canvas_background.dart';
import 'widgets/canvases_list_widgets.dart';

class CanvasesListScreen extends StatefulWidget {
  const CanvasesListScreen({
    required this.journalStore,
    super.key,
  });

  final LocalJournalStore journalStore;

  @override
  State<CanvasesListScreen> createState() => _CanvasesListScreenState();
}

class _CanvasesListScreenState extends State<CanvasesListScreen> {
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

  static const _gradients = [
    AppColors.violetOceanGradient,
    AppColors.cityCloudsGradient,
    AppColors.quietGardenGradient,
  ];

  bool _isLoading = true;
  List<JournalCanvas> _canvases = [];

  @override
  void initState() {
    super.initState();
    _loadCanvases();
  }

  Future<void> _loadCanvases() async {
    final canvases = await widget.journalStore.getCanvases();
    if (!mounted) return;
    setState(() {
      _canvases = canvases;
      _isLoading = false;
    });
  }

  String _formatDate(DateTime date) {
    final month = _shortMonths[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    return 'Updated $month $day, ${date.year}';
  }

  Future<void> _createCanvas() async {
    final controller = TextEditingController();

    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(
          'New Canvas',
          style: GoogleFonts.cormorantGaramond(
            color: AppColors.lightText,
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: GoogleFonts.inter(color: AppColors.lightBody),
          decoration: InputDecoration(
            hintText: 'Canvas title',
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
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (title == null || title.isEmpty) return;

    final id = _uuid.v4();
    await widget.journalStore.createCanvas(id: id, title: title);
    await _loadCanvases();
  }

  Future<void> _openCanvas(JournalCanvas canvas) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => CanvasJournalScreen(
          journalStore: widget.journalStore,
          canvasId: canvas.id,
          canvasTitle: canvas.title,
          onBack: () => Navigator.of(context).pop(),
          onOpenSettings: () {},
        ),
      ),
    );
    await _loadCanvases();
  }

  Future<void> _confirmDeleteCanvas(JournalCanvas canvas) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.panel,
        title: Text(
          'Delete canvas?',
          style: GoogleFonts.inter(
            color: AppColors.lightText,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'This will remove "${canvas.title}" and its items.',
          style: GoogleFonts.inter(color: AppColors.lightBody),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await widget.journalStore.deleteCanvas(canvas.id);
    await _loadCanvases();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CanvasBackground(
        child: SafeArea(
          child: Column(
            children: [
              CanvasesListHeader(
                onBackTap: () => Navigator.of(context).pop(),
                onAddTap: _createCanvas,
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    ScreenSize.width(context, 0.045),
                    ScreenSize.height(context, 0.01),
                    ScreenSize.width(context, 0.045),
                    ScreenSize.height(context, 0.02),
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(ScreenSize.width(context, 0.04)),
                    decoration: BoxDecoration(
                      color: AppColors.panel,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          )
                        : _canvases.isEmpty
                            ? Center(
                                child: Text(
                                  'No canvases yet.\nTap + to create a new canvas.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    color: AppColors.lightMuted,
                                    fontSize: ScreenSize.width(context, 0.036),
                                    height: 1.5,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                itemCount: _canvases.length,
                                separatorBuilder: (_, _) => SizedBox(
                                  height: ScreenSize.height(context, 0.014),
                                ),
                                itemBuilder: (context, index) {
                                  final canvas = _canvases[index];
                                  return CanvasListTile(
                                    title: canvas.title,
                                    subtitle: _formatDate(canvas.updatedAt),
                                    gradient: _gradients[
                                        index % _gradients.length],
                                    onTap: () => _openCanvas(canvas),
                                    onLongPress: () =>
                                        _confirmDeleteCanvas(canvas),
                                  );
                                },
                              ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
