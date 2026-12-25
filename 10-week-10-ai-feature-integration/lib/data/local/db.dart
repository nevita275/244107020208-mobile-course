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
    version: 2,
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
    },
  );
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
