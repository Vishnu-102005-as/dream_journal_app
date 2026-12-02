import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/screen_size.dart';

class CanvasBottomBar extends StatelessWidget {
  const CanvasBottomBar({
    required this.onAddPhoto,
    required this.onAddVideo,
    required this.onAddVoice,
    required this.onAddText,
    required this.onQuickAdd,
    super.key,
  });

  final VoidCallback onAddPhoto;
  final VoidCallback onAddVideo;
  final VoidCallback onAddVoice;
  final VoidCallback onAddText;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        ScreenSize.width(context, 0.03),
        ScreenSize.height(context, 0.012),
        ScreenSize.width(context, 0.04),
        ScreenSize.height(context, 0.016),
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
        children: [
          Expanded(
            child: _BottomBarAction(
              icon: Icons.image_outlined,
              label: 'Photo',
              onTap: onAddPhoto,
            ),
          ),
          Expanded(
            child: _BottomBarAction(
              icon: Icons.videocam_outlined,
              label: 'Video',
              onTap: onAddVideo,
            ),
          ),
          Expanded(
            child: _BottomBarAction(
              icon: Icons.mic_none_outlined,
              label: 'Voice',
              onTap: onAddVoice,
            ),
          ),
          Expanded(
            child: _BottomBarAction(
              icon: Icons.title_rounded,
              label: 'Text',
              onTap: onAddText,
            ),
          ),
          SizedBox(width: ScreenSize.width(context, 0.02)),
          _QuickAddButton(onTap: onQuickAdd),
        ],
      ),
    );
  }
}

class _BottomBarAction extends StatelessWidget {
  const _BottomBarAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: ScreenSize.height(context, 0.006),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: AppColors.darkText,
              size: ScreenSize.width(context, 0.055),
            ),
            SizedBox(height: ScreenSize.height(context, 0.004)),
            Text(
              label,
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: ScreenSize.width(context, 0.028),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAddButton extends StatelessWidget {
  const _QuickAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = ScreenSize.width(context, 0.135);

    return Material(
      color: AppColors.addButton,
      shape: const CircleBorder(),
      elevation: 6,
      shadowColor: AppColors.addButton.withValues(alpha: 0.45),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            Icons.add,
            color: AppColors.white,
            size: ScreenSize.width(context, 0.065),
          ),
        ),
      ),
    );
  }
}
