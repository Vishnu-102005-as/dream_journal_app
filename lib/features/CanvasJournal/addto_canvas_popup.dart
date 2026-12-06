import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import 'widgets/addto_canvas_widgets.dart';

class AddToCanvasPopup extends StatelessWidget {
  const AddToCanvasPopup({
    required this.onSelectPhoto,
    required this.onSelectVideo,
    required this.onSelectVoice,
    required this.onSelectText,
    required this.onClose,
    super.key,
  });

  final VoidCallback onSelectPhoto;
  final VoidCallback onSelectVideo;
  final VoidCallback onSelectVoice;
  final VoidCallback onSelectText;
  final VoidCallback onClose;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onSelectPhoto,
    required VoidCallback onSelectVideo,
    required VoidCallback onSelectVoice,
    required VoidCallback onSelectText,
  }) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.canvasDim,
      isScrollControlled: true,
      builder: (sheetContext) {
        return AddToCanvasPopup(
          onSelectPhoto: () => Navigator.of(sheetContext).pop('photo'),
          onSelectVideo: () => Navigator.of(sheetContext).pop('video'),
          onSelectVoice: () => Navigator.of(sheetContext).pop('voice'),
          onSelectText: () => Navigator.of(sheetContext).pop('text'),
          onClose: () => Navigator.of(sheetContext).pop(),
        );
      },
    );

    if (!context.mounted || choice == null) return;
    switch (choice) {
      case 'photo':
        onSelectPhoto();
      case 'video':
        onSelectVideo();
      case 'voice':
        onSelectVoice();
      case 'text':
        onSelectText();
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemSpacing = ScreenSize.height(context, 0.015);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        ScreenSize.width(context, 0.05),
        ScreenSize.height(context, 0.014),
        ScreenSize.width(context, 0.05),
        ScreenSize.height(context, 0.035),
      ),
      decoration: const BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PopupDragHandle(),
              SizedBox(height: ScreenSize.height(context, 0.02)),
              AddToCanvasHeader(onClose: onClose),
              SizedBox(height: ScreenSize.height(context, 0.02)),
              AddToCanvasOptionTile(
                icon: Icons.image_outlined,
                title: 'Photo',
                subtitle: 'Add an image from your gallery',
                onTap: onSelectPhoto,
              ),
              SizedBox(height: itemSpacing),
              AddToCanvasOptionTile(
                icon: Icons.videocam_outlined,
                title: 'Video',
                subtitle: 'Add a video from your gallery',
                onTap: onSelectVideo,
              ),
              SizedBox(height: itemSpacing),
              AddToCanvasOptionTile(
                icon: Icons.mic_none_outlined,
                title: 'Voice note',
                subtitle: 'Record a voice note',
                onTap: onSelectVoice,
              ),
              SizedBox(height: itemSpacing),
              AddToCanvasOptionTile(
                icon: Icons.title_rounded,
                title: 'Text',
                subtitle: 'Add a note or thought',
                onTap: onSelectText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
