import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/local/local_journal_store.dart';
import 'features/CanvasJournal/canvas_journal_screen.dart';
import 'features/CanvasJournal/canvases_list_screen.dart';
import 'features/Spots/calender_view_spots_screen.dart';
import 'features/Spots/spots_archieve_screen.dart';
import 'features/home/home_screen.dart';
import 'features/lock/app_lock_screen.dart';
import 'features/lock/passcode_storage.dart';
import 'features/settings/settings_screen.dart';

class DreamJournalApp extends StatefulWidget {
  const DreamJournalApp({
    required this.journalStore,
    this.passcodeStorage,
    super.key,
  });

  final LocalJournalStore journalStore;
  final PasscodeStorage? passcodeStorage;

  @override
  State<DreamJournalApp> createState() => _DreamJournalAppState();
}

class _DreamJournalAppState extends State<DreamJournalApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final PasscodeStorage _passcodeStorage;
  bool _checkingLock = true;
  bool _unlocked = false;
  int _homeRefreshVersion = 0;

  @override
  void initState() {
    super.initState();
    _passcodeStorage = widget.passcodeStorage ?? PasscodeStorage();
    _checkLockState();
  }

  Future<void> _checkLockState() async {
    final enabled = await _passcodeStorage.isAppLockEnabled();
    if (!mounted) return;
    setState(() {
      _unlocked = !enabled;
      _checkingLock = false;
    });
  }

  void _handleUnlocked() {
    setState(() {
      _unlocked = true;
    });
  }

  void _openSettings() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => SettingsScreen(
          journalStore: widget.journalStore,
        ),
      ),
    );
  }

  Future<void> _openCanvas() async {
    await _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => CanvasJournalScreen(
          journalStore: widget.journalStore,
          onBack: () => Navigator.of(context).pop(),
          onOpenSettings: _openSettings,
        ),
      ),
    );

    if (!mounted) return;
    setState(() {
      _homeRefreshVersion++;
    });
  }

  Future<void> _openCanvases() async {
    await _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => CanvasesListScreen(
          journalStore: widget.journalStore,
        ),
      ),
    );

    if (!mounted) return;
    setState(() {
      _homeRefreshVersion++;
    });
  }

  Future<void> _openSpots() async {
    await _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => SpotsArchieveScreen(
          journalStore: widget.journalStore,
          onSelectCanvas: () => Navigator.of(context).pop(),
          onOpenSettings: _openSettings,
        ),
      ),
    );

    if (!mounted) return;
    setState(() {
      _homeRefreshVersion++;
    });
  }

  Future<void> _openCalendarSpots() async {
    await _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => CalenderViewSpotsScreen(
          journalStore: widget.journalStore,
          onTapHome: () => Navigator.of(context).pop(),
          onTapCanvas: () {
            Navigator.of(context).pop();
            _openCanvases();
          },
          onOpenSettings: _openSettings,
        ),
      ),
    );

    if (!mounted) return;
    setState(() {
      _homeRefreshVersion++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Dream Journal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: _checkingLock
          ? const Scaffold(
              body: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.darkBackgroundGradient,
                ),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.activeTab),
                ),
              ),
            )
          : _unlocked
              ? HomeScreen(
                  key: ValueKey(_homeRefreshVersion),
                  journalStore: widget.journalStore,
                  onOpenCanvas: _openCanvas,
                  onOpenCanvases: _openCanvases,
                  onOpenSpots: _openSpots,
                  onOpenCalendarSpots: _openCalendarSpots,
                  onOpenSettings: _openSettings,
                )
              : AppLockScreen(onUnlocked: _handleUnlocked),
    );
  }
}