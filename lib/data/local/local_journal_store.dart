import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'journal_entry.dart';

class LocalJournalStore {
  LocalJournalStore();

  static const _databaseName = 'dream_journal.db';
  static const _databaseVersion = 2;
  static const _uuid = Uuid();

  Database? _database;

  Future<void> init() async {
    await database;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;

    final databasePath = p.join(
      await getDatabasesPath(),
      _databaseName,
    );

    _database = await openDatabase(
      databasePath,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createSchema,
      onUpgrade: (db, oldVersion, newVersion) async {
        await _migrateLegacySchemaIfNeeded(db);
      },
      onOpen: (db) async {
        await _migrateLegacySchemaIfNeeded(db);
      },
    );

    return _database!;
  }

  Future<void> _migrateLegacySchemaIfNeeded(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(entries)');
    final columnNames = columns.map((c) => c['name'] as String).toSet();

    const expectedColumns = {
      'id',
      'title',
      'body',
      'mode',
      'created_at',
      'canvas_id',
      'x',
      'y',
      'width',
      'height',
      'rotation',
      'z_index',
    };

    final hasLegacyColumns =
        columnNames.difference(expectedColumns).isNotEmpty ||
        !expectedColumns.every(columnNames.contains);

    if (!hasLegacyColumns) return;

    await db.execute('PRAGMA foreign_keys = OFF');
    await db.execute('DROP TABLE IF EXISTS media');
    await db.execute('DROP TABLE IF EXISTS entries');
    await _createEntriesAndMediaTables(db);
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS canvases (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await _createEntriesAndMediaTables(db);
  }

  Future<void> _createEntriesAndMediaTables(Database db) async {

    await db.execute('''
      CREATE TABLE entries (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        mode TEXT NOT NULL CHECK (mode IN ('canvas', 'spots')),
        created_at TEXT NOT NULL,
        canvas_id TEXT,
        x REAL NOT NULL DEFAULT 0,
        y REAL NOT NULL DEFAULT 0,
        width REAL NOT NULL DEFAULT 200,
        height REAL NOT NULL DEFAULT 150,
        rotation REAL NOT NULL DEFAULT 0,
        z_index INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (canvas_id) REFERENCES canvases(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE media (
        id TEXT PRIMARY KEY,
        entry_id TEXT NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('photo', 'video', 'audio')),
        file_path TEXT NOT NULL,
        original_name TEXT NOT NULL,
        imported_at TEXT NOT NULL,
        FOREIGN KEY (entry_id) REFERENCES entries(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS entries_created_at_idx ON entries(created_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS media_entry_id_idx ON media(entry_id)',
    );
  }

  Future<void> createCanvas({
    required String id,
    required String title,
  }) async {
    final now = DateTime.now().toIso8601String();

    await (await database).insert('canvases', {
      'id': id,
      'title': title,
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<List<JournalCanvas>> getCanvases() async {
    final rows = await (await database).query(
      'canvases',
      orderBy: 'updated_at DESC',
    );

    return rows.map(JournalCanvas.fromMap).toList();
  }

  Future<List<JournalEntry>> getEntriesForCanvas(String canvasId) async {
    final rows = await (await database).query(
      'entries',
      where: 'mode = ? AND canvas_id = ?',
      whereArgs: ['canvas', canvasId],
      orderBy: 'created_at DESC',
    );

    return rows.map(JournalEntry.fromMap).toList();
  }

  Future<JournalCanvas?> getCanvasById(String canvasId) async {
    final rows = await (await database).query(
      'canvases',
      where: 'id = ?',
      whereArgs: [canvasId],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return JournalCanvas.fromMap(rows.first);
  }

  Future<void> touchCanvas(String canvasId) async {
    await (await database).update(
      'canvases',
      {'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [canvasId],
    );
  }

  Future<void> deleteCanvas(String canvasId) async {
    await (await database).delete(
      'canvases',
      where: 'id = ?',
      whereArgs: [canvasId],
    );
  }

  Future<void> saveEntry(JournalEntry entry) async {
    final db = await database;
    final data = entry.toMap();
    final updatedCount = await db.update(
      'entries',
      data,
      where: 'id = ?',
      whereArgs: [entry.id],
    );

    if (updatedCount == 0) {
      await db.insert('entries', data);
    }

    if (entry.canvasId != null) {
      await touchCanvas(entry.canvasId!);
    }
  }

  Future<List<JournalEntry>> getRecentEntries({int limit = 3}) async {
    final rows = await (await database).query(
      'entries',
      orderBy: 'created_at DESC',
      limit: limit,
    );

    return rows.map(JournalEntry.fromMap).toList();
  }

  Future<List<JournalEntry>> getEntriesForMode(String mode) async {
    final rows = await (await database).query(
      'entries',
      where: 'mode = ?',
      whereArgs: [mode],
      orderBy: 'created_at DESC',
    );

    return rows.map(JournalEntry.fromMap).toList();
  }

  /// Copies a selected media file into the app's private storage,
  /// then records its path in SQLite.
  Future<JournalMedia> importMedia({
    required String entryId,
    required String sourcePath,
    required String type,
  }) async {
    if (!['photo', 'video', 'audio'].contains(type)) {
      throw ArgumentError.value(type, 'type', 'Unsupported media type');
    }

    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('Selected media file not found', sourcePath);
    }

    final mediaDirectory = await getApplicationDocumentsDirectory();
    final journalDirectory = Directory(
      p.join(mediaDirectory.path, 'dream_journal_media'),
    );
    await journalDirectory.create(recursive: true);

    final id = _uuid.v4();
    final originalName = p.basename(sourcePath);
    final extension = p.extension(originalName);
    final destinationPath = p.join(
      journalDirectory.path,
      '$id$extension',
    );

    await source.copy(destinationPath);

    final media = JournalMedia(
      id: id,
      entryId: entryId,
      type: type,
      filePath: destinationPath,
      originalName: originalName,
      importedAt: DateTime.now(),
    );

    try {
      await (await database).insert('media', {
        'id': media.id,
        'entry_id': media.entryId,
        'type': media.type,
        'file_path': media.filePath,
        'original_name': media.originalName,
        'imported_at': media.importedAt.toIso8601String(),
      });
    } catch (_) {
      await File(destinationPath).delete();
      rethrow;
    }

    return media;
  }

  Future<List<JournalMedia>> getMediaForEntry(String entryId) async {
    final rows = await (await database).query(
      'media',
      where: 'entry_id = ?',
      whereArgs: [entryId],
      orderBy: 'imported_at ASC',
    );

    return rows.map(JournalMedia.fromMap).toList();
  }

  Future<void> deleteMedia(String mediaId) async {
    final db = await database;
    final rows = await db.query(
      'media',
      columns: ['file_path'],
      where: 'id = ?',
      whereArgs: [mediaId],
      limit: 1,
    );

    if (rows.isEmpty) return;

    await db.delete('media', where: 'id = ?', whereArgs: [mediaId]);

    final file = File(rows.first['file_path'] as String);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteEntry(String entryId) async {
    final db = await database;
    final media = await getMediaForEntry(entryId);

    await db.delete('entries', where: 'id = ?', whereArgs: [entryId]);

    for (final item in media) {
      final file = File(item.filePath);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
