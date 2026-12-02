import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/local/local_journal_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final journalStore = LocalJournalStore();
  await journalStore.init();

  runApp(DreamJournalApp(journalStore: journalStore));
}