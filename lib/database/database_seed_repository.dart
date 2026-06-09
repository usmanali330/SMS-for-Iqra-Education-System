import 'package:sqflite/sqflite.dart';

import 'database_constants.dart';

/// Helper methods to support seeding at scale.
class DatabaseSeedRepository {
  static Future<void> batchInsert(
    Database db, {
    required String table,
    required List<Map<String, dynamic>> rows,
    int chunkSize = 500,
  }) async {
    if (rows.isEmpty) return;

    for (var i = 0; i < rows.length; i += chunkSize) {
      final chunk = rows.sublist(i, i + chunkSize > rows.length ? rows.length : i + chunkSize);
      await db.transaction((txn) async {
        // sqflite batch API
        final batch = txn.batch();
        for (final row in chunk) {
          batch.insert(table, row);
        }
        await batch.commit(noResult: true);
      });
    }
  }

  static Future<void> ensureSingleRowSetting(Database db) async {
    // Prevent multiple settings rows.
    await db.transaction((txn) async {
      final count = (await txn.rawQuery('SELECT COUNT(*) AS c FROM ${DatabaseConstants.tableSettings}'));
      final c = (count.first['c'] as num?)?.toInt() ?? 0;
      if (c <= 1) return;

      // Delete everything except the smallest id.
      await txn.execute('''
        DELETE FROM ${DatabaseConstants.tableSettings}
        WHERE id NOT IN (
          SELECT id FROM ${DatabaseConstants.tableSettings} ORDER BY id LIMIT 1
        )
      ''');
    });
  }
}

