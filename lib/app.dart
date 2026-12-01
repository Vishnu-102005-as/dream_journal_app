import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

class DreamJournalApp extends StatelessWidget{
  const DreamJournalApp ({super.key});

  @override
  Widget build(BuildContext context){
    return MaterialApp(
      title: 'Dream Journal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const Scaffold(
        body: Center(
          child: Text('Dream Journal'),
        ),
      )
    );
  }
}