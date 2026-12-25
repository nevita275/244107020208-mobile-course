import 'package:sqflite/sqflite.dart';

import '../../../data/local/db.dart';

const maxAiRequestsPerDay = 20;

class AiChatStore {
  AiChatStore({Future<Database> Function()? openDb})
    : _openDb = openDb ?? openNotesDb;

  final Future<Database> Function() _openDb;

  Future<String?> readCachedAnswer(String cacheKey) async {
    final db = await _openDb();
    final rows = await db.query(
      'ai_chat_cache',
      columns: ['answer'],
      where: 'cache_key = ?',
      whereArgs: [cacheKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['answer'] as String;
  }

  Future<void> saveCachedAnswer(String cacheKey, String answer) async {
    final db = await _openDb();
    await db.insert('ai_chat_cache', {
      'cache_key': cacheKey,
      'answer': answer,
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<bool> tryConsumeDailyRequest({DateTime? now}) async {
    final db = await _openDb();
    final date = _dateKey(now ?? DateTime.now());
    return db.transaction((transaction) async {
      final rows = await transaction.query(
        'ai_request_usage',
        columns: ['request_count'],
        where: 'usage_date = ?',
        whereArgs: [date],
        limit: 1,
      );
      final count = rows.isEmpty ? 0 : rows.first['request_count'] as int;
      if (count >= maxAiRequestsPerDay) return false;

      await transaction.insert('ai_request_usage', {
        'usage_date': date,
        'request_count': count + 1,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      return true;
    });
  }

  String _dateKey(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
