import 'package:sqflite/sqflite.dart';

import '../database/database_constants.dart';
import '../database/database_helper.dart';
import '../models/season_timetable_model.dart';

class SeasonTimetableRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<SeasonTimetablePeriod>> loadSeason(String season) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    await db.transaction((txn) async {
      final existing = await txn.query(
        DatabaseConstants.tableSeasonTimetablePeriods,
        where: 'season = ?',
        whereArgs: [season],
        limit: 1,
      );
      if (existing.isNotEmpty) return;
      const defaults = [
        ('08:00', '08:45', false, ''),
        ('08:45', '09:30', false, ''),
        ('09:30', '10:15', false, ''),
        ('10:15', '10:45', true, 'Break'),
        ('10:45', '11:30', false, ''),
        ('11:30', '12:15', false, ''),
        ('12:15', '13:00', false, ''),
      ];
      for (var index = 0; index < defaults.length; index++) {
        final item = defaults[index];
        final periodId = await txn.insert(
          DatabaseConstants.tableSeasonTimetablePeriods,
          {
            'season': season,
            'sort_order': index,
            'start_time': item.$1,
            'end_time': item.$2,
            'is_break': item.$3 ? 1 : 0,
            'label': item.$4,
          },
        );
        for (var day = 1; day <= 6; day++) {
          await txn.insert(DatabaseConstants.tableSeasonTimetableCells, {
            'period_id': periodId,
            'day': day,
            'text': '',
          });
        }
      }
    });

    final periodRows = await db.query(
      DatabaseConstants.tableSeasonTimetablePeriods,
      where: 'season = ?',
      whereArgs: [season],
      orderBy: 'sort_order ASC, id ASC',
    );
    final periods = <SeasonTimetablePeriod>[];
    for (final row in periodRows) {
      final id = row['id'] as int;
      final cellRows = await db.query(
        DatabaseConstants.tableSeasonTimetableCells,
        where: 'period_id = ?',
        whereArgs: [id],
      );
      final cells = <int, String>{for (var day = 1; day <= 6; day++) day: ''};
      for (final cell in cellRows) {
        cells[cell['day'] as int] = cell['text'] as String? ?? '';
      }
      periods.add(SeasonTimetablePeriod.fromMap(row, cells));
    }
    return periods;
  }

  Future<void> saveSeason(
    String season,
    List<SeasonTimetablePeriod> periods,
  ) async {
    final db = await _dbHelper.database;
    if (db == null) return;
    await db.transaction((txn) async {
      final oldRows = await txn.query(
        DatabaseConstants.tableSeasonTimetablePeriods,
        columns: ['id'],
        where: 'season = ?',
        whereArgs: [season],
      );
      final keepIds = periods.map((period) => period.id).whereType<int>().toSet();
      for (final row in oldRows) {
        final id = row['id'] as int;
        if (!keepIds.contains(id)) {
          await txn.delete(
            DatabaseConstants.tableSeasonTimetablePeriods,
            where: 'id = ?',
            whereArgs: [id],
          );
        }
      }

      for (var index = 0; index < periods.length; index++) {
        final period = periods[index];
        final data = {
          'season': season,
          'sort_order': index,
          'start_time': period.startTime,
          'end_time': period.endTime,
          'is_break': period.isBreak ? 1 : 0,
          'label': period.label,
        };
        if (period.id == null) {
          period.id = await txn.insert(
            DatabaseConstants.tableSeasonTimetablePeriods,
            data,
          );
        } else {
          await txn.update(
            DatabaseConstants.tableSeasonTimetablePeriods,
            data,
            where: 'id = ? AND season = ?',
            whereArgs: [period.id, season],
          );
        }
        for (var day = 1; day <= 6; day++) {
          await txn.insert(
            DatabaseConstants.tableSeasonTimetableCells,
            {
              'period_id': period.id,
              'day': day,
              'text': period.cells[day] ?? '',
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }
}
