import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/lock/app_lock_screen.dart';

class DreamJournalApp extends StatefulWidget {
  const DreamJournalApp({super.key});

  @override
  State<DreamJournalApp> createState() => _DreamJournalAppState();
}

class _DreamJournalAppState extends State<DreamJournalApp> {
  bool _unlocked = false;

  void _handleUnlocked() {
    setState(() {
      _unlocked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dream Journal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: _unlocked
          ? const Scaffold(
              body: Center(
                child: Text('Dream Journal'),
              ),
            )
          : AppLockScreen(onUnlocked: _handleUnlocked),
    );
  }
}