import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class LocalJournalStore {
  LocalJournalStore._();

  static final LocalJournalStore instance = LocalJournalStore._();

  final Uuid _uuid = const Uuid();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = p.join(await getDatabasesPath(), 'dream_journal.db');

    _database = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE CANVASES(
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
        ''');

        await db.execute('''
          CREATE TABLE entries (
            id TEXT PRIMARY KEY,
            mode TEXT NOT NULL,
            kind TEXT NOT NULL,
            title TEXT,
            body TEXT,
            dream_date TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,

            canvas_id TEXT,
            x REAL,
            y REAL,
            width REAL,
            height REAL,
            rotation REAL NOT NULL DEFAULT 0,
            z_index INTEGER NOT NULL DEFAULT 0,

            media_path TEXT,
            media_mime_type TEXT,
            media_duration_ms INTEGER,

            FOREIGN KEY (canvas_id) REFERENCES canvases(id)
              ON DELETE CASCADE
          )
        ''');

        await db.execute(
          'CREATE INDEX entries_mode_date ON entries(mode, dream_date)',
        );

        await db.execute(
          'CREATE INDEX entries_canvas_z ON entries(canvas_id, z_index)',
        );
      },
    );
    return _database!;
  }

  Future<String> createCanvas({String title = 'My Dream Canvas'}) async {
    final db = await database;
    final id = _uuid.v4();
    final now = DateTime.now().toIso8601String();

    await db.insert('canvases', {
      'id': id,
      'title': title,
      'created_at': now,
      'updated_at': now,
    });
    return id;
  }

  Future<String> saveText({
    required String mode,
    required String text,
    required DateTime dreamDate,
    String? title,
    String? canvasId,
    double? x,
    double? y,
    double? width,
    double? height,
    double rotation = 0,
    int zIndex = 0,
  }) async {
    final db = await database;
    final id = _uuid.v4();
    final now = DateTime.now().toIso8601String();

    await db.insert('entries', {
      'id': id,
      'mode': mode,
      'kind': 'text',
      'title': title,
      'body': text,
      'dream_date': _dateOnly(dreamDate),
      'created_at': now,
      'updated_at': now,
      'canvas_id': canvasId,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
      'rotation': rotation,
      'z_index': zIndex,
    });
    return id;
  }

  Future<String> importMedia({
    required File sourceFile,
    required String kind,
    required DateTime dreamDate,
    required String mode,
    String? canvasId,
    String? title,
    String? mimeType,
    int? durationMs,
    double? x,
    double? y,
    double? width,
    double? height,
    double rotation = 0,
    int zIndex = 0,
  }) async {
    if (!{'image', 'video', 'audio'}.contains(kind)) {
      throw ArgumentError.value(kind, 'kind', 'Unsupported media type');
    }
    final documents = await getApplicationDocumentsDirectory();
    final mediaDir = Directory(
      p.join(documents.path, 'dream_journal', 'media'),
    );
    await mediaDir.create(recursive: true);
    final id = _uuid.v4();
    final extension = p.extension(sourceFile.path);
    final destination = File(p.join(mediaDir.path, '$id$extension'));

    await sourceFile.copy(destination.path);
    try {
      final db = await database;
      final now = DateTime.now().toIso8601String();
      await db.insert('entries', {
        'id': id,
        'mode': mode,
        'kind': kind,
        'title': title,
        'dream_date': _dateOnly(dreamDate),
        'created_at': now,
        'updated_at': now,
        'canvas_id': canvasId,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'z_index': zIndex,
        'media_path': destination.path,
        'media_mime_type': mimeType,
        'media_duration_ms': durationMs,
      });

      return id;
    } catch (_) {
      if (await destination.exists()) {
        await destination.delete();
      }
      rethrow;
    }
  }

  Future<List<Map<String, Object?>>> loadCanvas(String canvasId) async {
    final db = await database;
    return db.query(
      'entries',
      where: 'canvas_id = ?',
      whereArgs: [canvasId],
      orderBy: 'z_index ASC',
    );
  }

  Future<List<Map<String, Object?>>> loadSpotsForMonth(DateTime month) async {
    final db = await database;
    final monthPrefix =
        '${month.year.toString().padLeft(4, '0')}-'
        '${month.month.toString().padLeft(2, '0')}';

    return db.query(
      'entries',
      where: 'mode = ? AND dream_date LIKE ?',
      whereArgs: ['spots', '$monthPrefix%'],
      orderBy: 'dream_date DESC, created_at DESC',
    );
  }

  Future<void> deleteEntry(String id) async {
    final db = await database;
    final rows = await db.query(
      'entries',
      columns: ['media_path'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return;

    final mediaPath = rows.first['media_path'] as String?;
    await db.delete('entries', where: 'id = ?', whereArgs: [id]);

    if (mediaPath != null) {
      final file = File(mediaPath);
      if (await file.exists()) await file.delete();
    }
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
