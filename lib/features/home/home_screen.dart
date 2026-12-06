import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';
import '../../data/local/journal_entry.dart';
import '../../data/local/local_journal_store.dart';
import '../CanvasJournal/story_detail.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.journalStore,
    required this.onOpenCanvas,
    required this.onOpenCanvases,
    required this.onOpenSpots,
    required this.onOpenCalendarSpots,
    required this.onOpenSettings,
    super.key,
  });

  final LocalJournalStore journalStore;
  final VoidCallback onOpenCanvas;
  final VoidCallback onOpenCanvases;
  final VoidCallback onOpenSpots;
  final VoidCallback onOpenCalendarSpots;
  final VoidCallback onOpenSettings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedMode = 0;
  int _selectedTab = 0;
  bool _isLoading = true;
  List<_RecentDreamItem> _recentDreams = const [];

  @override
  void initState() {
    super.initState();
    _loadRecentDreams();
  }

  Future<void> _loadRecentDreams() async {
    final entries = await widget.journalStore.getRecentEntries(limit: 3);
    final items = await Future.wait(
      entries.map((entry) async {
        final media = await widget.journalStore.getMediaForEntry(entry.id);
        return _RecentDreamItem(entry: entry, media: media);
      }),
    );

    if (!mounted) return;
    setState(() {
      _recentDreams = items;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF24166B),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  ScreenSize.width(context, 0.05),
                  ScreenSize.height(context, 0.018),
                  ScreenSize.width(context, 0.05),
                  ScreenSize.height(context, 0.025),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HomeHeader(
                      onSettingsTap: widget.onOpenSettings,
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.025)),
                    _ModeSwitch(
                      selectedIndex: _selectedMode,
                      onChanged: (index) {
                        setState(() => _selectedMode = index);
                        if (index == 1) {
                          widget.onOpenSpots();
                        }
                      },
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.025)),
                    Text(
                      'Recent dreams',
                      style: GoogleFonts.inter(
                        color: AppColors.darkText,
                        fontSize: ScreenSize.width(context, 0.035),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: ScreenSize.height(context, 0.012)),
                    if (_isLoading)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: ScreenSize.height(context, 0.03),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.activeTab,
                          ),
                        ),
                      )
                    else if (_recentDreams.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: ScreenSize.width(context, 0.04),
                          vertical: ScreenSize.height(context, 0.025),
                        ),
                        margin: EdgeInsets.only(
                          bottom: ScreenSize.height(context, 0.012),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.homeTile2.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'No dreams recorded yet',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            color: AppColors.darkMuted,
                            fontSize: ScreenSize.width(context, 0.032),
                          ),
                        ),
                      )
                    else
                      ..._recentDreams.asMap().entries.map(
                        (item) => Padding(
                          padding: EdgeInsets.only(
                            bottom: ScreenSize.height(context, 0.012),
                          ),
                          child: _RecentDreamTile(
                            item: item.value,
                            index: item.key,
                            onTap: () async {
                              final dream = item.value;
                              if (dream.entry.mode == 'canvas') {
                                widget.onOpenCanvas();
                                return;
                              }
                              final changed =
                                  await Navigator.of(context).push<bool>(
                                MaterialPageRoute<bool>(
                                  builder: (_) => StoryDetailScreen(
                                    journalStore: widget.journalStore,
                                    entry: dream.entry,
                                    media: dream.media,
                                  ),
                                ),
                              );
                              if (changed == true) {
                                await _loadRecentDreams();
                              }
                            },
                          ),
                        ),
                      ),
                    SizedBox(height: ScreenSize.height(context, 0.005)),
                    Row(
                      children: [
                        Expanded(
                          child: _ModeCard(
                            title: 'Canvas Journal',
                            subtitle: 'Freeform & creative',
                            icon: Icons.edit_outlined,
                            gradient: const [
                              Color(0xFF7049D2),
                              Color(0xFF5030A9),
                            ],
                            onTap: widget.onOpenCanvas,
                          ),
                        ),
                        SizedBox(width: ScreenSize.width(context, 0.025)),
                        Expanded(
                          child: _ModeCard(
                            title: 'Spots On',
                            subtitle: 'Date organized',
                            icon: Icons.calendar_month_outlined,
                            gradient: const [
                              Color(0xFFB98AF2),
                              Color(0xFF8657D5),
                            ],
                            onTap: widget.onOpenSpots,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            _HomeBottomBar(
              selectedIndex: _selectedTab,
              onTap: (index) {
                setState(() => _selectedTab = index);
                switch (index) {
                  case 1:
                    widget.onOpenCanvases();
                  case 2:
                    widget.onOpenCalendarSpots();
                  case 3:
                    widget.onOpenSettings();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onSettingsTap});

  final VoidCallback onSettingsTap;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.nightlight_round,
              color: AppColors.darkText,
              size: ScreenSize.width(context, 0.045),
            ),
            SizedBox(width: ScreenSize.width(context, 0.025)),
            Text(
              'Dream Journal',
              style: GoogleFonts.cormorantGaramond(
                color: AppColors.darkText,
                fontWeight: FontWeight.w600,
                fontSize: ScreenSize.width(context, 0.044),
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: onSettingsTap,
              icon: Icon(
                Icons.wb_sunny_outlined,
                color: AppColors.darkText,
                size: ScreenSize.width(context, 0.045),
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        Text(
          _greeting,
          style: GoogleFonts.inter(
            color: AppColors.darkMuted,
            fontSize: ScreenSize.width(context, 0.029),
          ),
        ),
      ],
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: ScreenSize.height(context, 0.042),
      padding: EdgeInsets.all(ScreenSize.width(context, 0.008)),
      decoration: BoxDecoration(
        color: AppColors.homeTile2.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _ModeSwitchButton(
            label: '✎  Canvas',
            isSelected: selectedIndex == 0,
            onTap: () => onChanged(0),
          ),
          _ModeSwitchButton(
            label: '☰  Spots On',
            isSelected: selectedIndex == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }
}

class _ModeSwitchButton extends StatelessWidget {
  const _ModeSwitchButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFA986F3)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              color: AppColors.darkText,
              fontSize: ScreenSize.width(context, 0.029),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentDreamItem {
  const _RecentDreamItem({
    required this.entry,
    required this.media,
  });

  final JournalEntry entry;
  final List<JournalMedia> media;
}

class _RecentDreamTile extends StatelessWidget {
  const _RecentDreamTile({
    required this.item,
    required this.index,
    required this.onTap,
  });

  final _RecentDreamItem item;
  final int index;
  final VoidCallback onTap;

  static const _months = [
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

  static const _palettes = [
    [Color(0xFFCB9AFF), Color(0xFF6544B8)],
    [Color(0xFFE0A5FF), Color(0xFF9A6BD2)],
    [Color(0xFF86D2C0), Color(0xFF35558F)],
  ];

  String _formatDate(DateTime date) {
    final month = _months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    return '$month $day, ${date.year}';
  }

  String _formatDetail() {
    final photos = item.media.where((m) => m.type == 'photo').length;
    if (photos > 0) {
      return '▧  $photos ${photos == 1 ? 'photo' : 'photos'}';
    }

    final videos = item.media.where((m) => m.type == 'video').length;
    if (videos > 0) {
      return '▶  $videos ${videos == 1 ? 'video' : 'videos'}';
    }

    final audio = item.media.where((m) => m.type == 'audio').length;
    if (audio > 0) {
      return '◷  $audio ${audio == 1 ? 'audio' : 'audio clips'}';
    }

    return item.entry.mode == 'canvas' ? '✎  Canvas' : '☰  Spots On';
  }

  @override
  Widget build(BuildContext context) {
    final colors = _palettes[index % _palettes.length];
    final title =
        item.entry.title.trim().isEmpty ? 'Untitled dream' : item.entry.title;

    return Material(
      color: const Color(0xFFF0E9FF),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: ScreenSize.height(context, 0.079),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: ScreenSize.width(context, 0.025),
            ),
            child: Row(
              children: [
                Container(
                  width: ScreenSize.width(context, 0.15),
                  height: ScreenSize.width(context, 0.12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: colors,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                SizedBox(width: ScreenSize.width(context, 0.03)),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF29204F),
                          fontSize: ScreenSize.width(context, 0.032),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: ScreenSize.height(context, 0.003)),
                      Text(
                        _formatDate(item.entry.createdAt),
                        style: GoogleFonts.inter(
                          color: const Color(0xFF655D7C),
                          fontSize: ScreenSize.width(context, 0.027),
                        ),
                      ),
                      Text(
                        _formatDetail(),
                        style: GoogleFonts.inter(
                          color: const Color(0xFF655D7C),
                          fontSize: ScreenSize.width(context, 0.025),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: const Color(0xFF655D7C),
                  size: ScreenSize.width(context, 0.05),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: EdgeInsets.all(ScreenSize.width(context, 0.03)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: ScreenSize.height(context, 0.1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: AppColors.darkText,
                  size: ScreenSize.width(context, 0.05),
                ),
                SizedBox(height: ScreenSize.height(context, 0.014)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.cormorantGaramond(
                        color: AppColors.darkText,
                        fontWeight: FontWeight.w600,
                        fontSize: ScreenSize.width(context, 0.039),
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        color: AppColors.darkText.withValues(alpha: 0.8),
                        fontSize: ScreenSize.width(context, 0.025),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBottomBar extends StatelessWidget {
  const _HomeBottomBar({
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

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
        color: const Color(0xFF1D135B),
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: Row(
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final isSelected = selectedIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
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
