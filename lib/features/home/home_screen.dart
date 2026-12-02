import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/screen_size.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.onOpenCanvas,
    required this.onOpenSpots,
    required this.onOpenSettings,
    super.key,
  });

  final VoidCallback onOpenCanvas;
  final VoidCallback onOpenSpots;
  final VoidCallback onOpenSettings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedMode = 0;
  int _selectedTab = 0;

  static const _dreams = [
    _Dream(
      title: 'The violet ocean',
      date: 'Nov 18, 2026',
      detail: '◷  02:24',
      colors: [Color(0xFFCB9AFF), Color(0xFF6544B8)],
    ),
    _Dream(
      title: 'A city in the clouds',
      date: 'Nov 12, 2026',
      detail: '▧  3 photos',
      colors: [Color(0xFFE0A5FF), Color(0xFF9A6BD2)],
    ),
    _Dream(
      title: 'The quiet garden',
      date: 'Nov 03, 2026',
      detail: '◷  0:18',
      colors: [Color(0xFF86D2C0), Color(0xFF35558F)],
    ),
  ];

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
                        if (index == 0) {
                          widget.onOpenCanvas();
                        } else {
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
                    ..._dreams.map(
                          (dream) => Padding(
                        padding: EdgeInsets.only(
                          bottom: ScreenSize.height(context, 0.012),
                        ),
                        child: _RecentDreamTile(
                          dream: dream,
                          onTap: widget.onOpenSpots,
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
                    widget.onOpenCanvas();
                  case 2:
                    widget.onOpenSpots();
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
          'Good evening',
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

class _Dream {
  const _Dream({
    required this.title,
    required this.date,
    required this.detail,
    required this.colors,
  });

  final String title;
  final String date;
  final String detail;
  final List<Color> colors;
}

class _RecentDreamTile extends StatelessWidget {
  const _RecentDreamTile({
    required this.dream,
    required this.onTap,
  });

  final _Dream dream;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                      colors: dream.colors,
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
                        dream.title,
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
                        dream.date,
                        style: GoogleFonts.inter(
                          color: const Color(0xFF655D7C),
                          fontSize: ScreenSize.width(context, 0.027),
                        ),
                      ),
                      Text(
                        dream.detail,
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
          height: ScreenSize.height(context, 0.13),
          padding: EdgeInsets.all(ScreenSize.width(context, 0.03)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradient,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: AppColors.darkText,
                size: ScreenSize.width(context, 0.05),
              ),
              const Spacer(),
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
