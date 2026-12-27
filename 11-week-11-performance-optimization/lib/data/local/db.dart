import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Membuka database lokal dan membuat tabel yang dipakai codelab.
Future<Database> openNotesDb() async {
  if (defaultTargetPlatform == TargetPlatform.windows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  final dir = await getDatabasesPath();
  return openDatabase(
    p.join(dir, 'offline_notes.db'),
    version: 3,
    onCreate: (db, version) async {
      await db.execute('''
				CREATE TABLE notes(
					id INTEGER PRIMARY KEY AUTOINCREMENT,
					title TEXT NOT NULL,
					body TEXT NOT NULL DEFAULT '',
					updated_at TEXT NOT NULL,
					dirty INTEGER NOT NULL DEFAULT 0
				)
			''');
      await _createMetadataTable(db);
      await db.execute('''
				CREATE TABLE cached_posts(
					id INTEGER PRIMARY KEY,
					payload TEXT NOT NULL,
					cached_at TEXT NOT NULL
				)
			''');
      await _createAiChatTables(db);
    },
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await _createAiChatTables(db);
      }
      if (oldVersion < 3) {
        await _createMetadataTable(db);
      }
    },
  );
}

Future<void> _createMetadataTable(DatabaseExecutor db) async {
  await db.execute('''
    CREATE TABLE IF NOT EXISTS app_metadata(
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
  ''');
}

Future<int> seedTestNotes(Database db, {int count = 500}) async {
  await _createMetadataTable(db);
  final marker = await db.query(
    'app_metadata',
    where: 'key = ?',
    whereArgs: ['seed_notes_v1'],
  );
  if (marker.isNotEmpty) return 0;

  final batch = db.batch();
  final now = DateTime.now();
  for (var i = 1; i <= count; i++) {
    batch.insert('notes', {
      'title': 'Catatan Uji $i',
      'body': 'Data performa untuk skenario baseline catatan $i',
      'updated_at': now
          .subtract(Duration(minutes: i))
          .toUtc()
          .toIso8601String(),
      'dirty': 0,
    });
  }
  await batch.commit(noResult: true);
  await db.insert('app_metadata', {
    'key': 'seed_notes_v1',
    'value': '500',
  });
  return count;
}

Future<int> seedTestNotesIfRequested(bool enabled) async {
  if (!enabled) return 0;
  final db = await openNotesDb();
  return seedTestNotes(db);
}

Future<void> _createAiChatTables(DatabaseExecutor db) async {
  await db.execute('''
    CREATE TABLE ai_chat_cache(
      cache_key TEXT PRIMARY KEY,
      answer TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
  ''');
  await db.execute('''
    CREATE TABLE ai_request_usage(
      usage_date TEXT PRIMARY KEY,
      request_count INTEGER NOT NULL
    )
  ''');
}
