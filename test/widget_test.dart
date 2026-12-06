import 'package:dream_journal_app/app.dart';
import 'package:dream_journal_app/data/local/journal_entry.dart';
import 'package:dream_journal_app/data/local/local_journal_store.dart';
import 'package:dream_journal_app/features/lock/passcode_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeJournalStore extends LocalJournalStore {
  final List<JournalCanvas> canvases = [];
  final List<JournalEntry> entries = [];

  @override
  Future<void> init() async {}

  @override
  Future<void> createCanvas({required String id, required String title}) async {
    final now = DateTime.now();
    canvases.add(
      JournalCanvas(id: id, title: title, createdAt: now, updatedAt: now),
    );
  }

  @override
  Future<List<JournalCanvas>> getCanvases() async => List.of(canvases);

  @override
  Future<List<JournalEntry>> getRecentEntries({int limit = 3}) async =>
      entries.take(limit).toList();

  @override
  Future<List<JournalEntry>> getEntriesForMode(String mode) async =>
      entries.where((e) => e.mode == mode).toList();

  @override
  Future<List<JournalEntry>> getEntriesForCanvas(String canvasId) async =>
      entries.where((e) => e.mode == 'canvas' && e.canvasId == canvasId).toList();

  @override
  Future<void> saveEntry(JournalEntry entry) async {
    entries.removeWhere((e) => e.id == entry.id);
    entries.insert(0, entry);
  }

  @override
  Future<List<JournalMedia>> getMediaForEntry(String entryId) async => const [];
}

class _UnlockedPasscodeStorage extends PasscodeStorage {
  @override
  Future<bool> isAppLockEnabled() async => false;

  @override
  Future<bool> hasPasscode() async => false;
}

void main() {
  testWidgets('DreamJournalApp renders HomeScreen when app lock is disabled',
      (WidgetTester tester) async {
    final store = _FakeJournalStore();
    await tester.pumpWidget(
      DreamJournalApp(
        journalStore: store,
        passcodeStorage: _UnlockedPasscodeStorage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dream Journal'), findsOneWidget);
    expect(find.text('Recent dreams'), findsOneWidget);
    expect(find.text('No dreams recorded yet'), findsOneWidget);
    expect(find.text('Canvas Journal'), findsOneWidget);
    expect(find.text('Spots On'), findsAtLeastNWidgets(1));
  });

  testWidgets('Navbar Canvas tab opens All Canvases screen',
      (WidgetTester tester) async {
    final store = _FakeJournalStore();
    await store.createCanvas(id: 'c1', title: 'Starlight');

    await tester.pumpWidget(
      DreamJournalApp(
        journalStore: store,
        passcodeStorage: _UnlockedPasscodeStorage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Canvas').last);
    await tester.pumpAndSettle();

    expect(find.text('All Canvases'), findsOneWidget);
    expect(find.text('Starlight'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });

  testWidgets('Can add a text note to CanvasJournalScreen via + popup',
      (WidgetTester tester) async {
    final store = _FakeJournalStore();
    await store.createCanvas(id: 'c1', title: 'Starlight');

    await tester.pumpWidget(
      DreamJournalApp(
        journalStore: store,
        passcodeStorage: _UnlockedPasscodeStorage(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Canvas').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Starlight'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Add a note or thought'));
    await tester.tap(find.text('Add a note or thought'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'A beach of stars');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('A beach of stars'), findsOneWidget);
    expect(store.entries.length, 1);
  });
}
