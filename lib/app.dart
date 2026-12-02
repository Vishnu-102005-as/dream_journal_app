import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'data/local/local_journal_store.dart';
import 'features/CanvasJournal/canvas_journal_screen.dart';
import 'features/home/home_screen.dart';
import 'features/lock/app_lock_screen.dart';

class DreamJournalApp extends StatefulWidget {
  const DreamJournalApp({
    required this.journalStore,
    super.key,
  });

  final LocalJournalStore journalStore;

  @override
  State<DreamJournalApp> createState() => _DreamJournalAppState();
}

class _DreamJournalAppState extends State<DreamJournalApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  bool _unlocked = false;
  int _homeRefreshVersion = 0;

  void _handleUnlocked() {
    setState(() {
      _unlocked = true;
    });
  }

  Future<void> _openCanvas() async {
    await _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (context) => CanvasJournalScreen(
          journalStore: widget.journalStore,
          onBack: () => Navigator.of(context).pop(),
          onOpenSettings: () {},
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
      home: _unlocked
          ? HomeScreen(
              key: ValueKey(_homeRefreshVersion),
              journalStore: widget.journalStore,
              onOpenCanvas: _openCanvas,
              onOpenSpots: () {},
              onOpenSettings: () {},
            )
          : AppLockScreen(onUnlocked: _handleUnlocked),
    );
  }
}