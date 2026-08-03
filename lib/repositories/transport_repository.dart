import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/models.dart';

class TransportRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Vehicle Operations
  Future<int> insertVehicle(TransportVehicle vehicle) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = vehicle.toJson();
    data.remove('id');
    return await db.insert(DatabaseConstants.tableTransportVehicles, data);
  }

  Future<List<TransportVehicle>> getAllVehicles({
    String? search,
    String? status,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    String? whereClause;
    List<dynamic> whereArgs = [];

    if (search != null || status != null) {
      List<String> conditions = [];
      if (search != null) {
        conditions.add(
          '(vehicle_number LIKE ? OR vehicle_name LIKE ? OR route LIKE ?)',
        );
        whereArgs.addAll(['%$search%', '%$search%', '%$search%']);
      }
      if (status != null) {
        conditions.add('status = ?');
        whereArgs.add(status);
      }
      whereClause = conditions.join(' AND ');
    }

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTransportVehicles,
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: await _vehicleOrderBy(db),
    );

    return List.generate(
      maps.length,
      (i) => TransportVehicle.fromJson(maps[i]),
    );
  }

  Future<String> _vehicleOrderBy(Database db) async {
    final columns = await db.rawQuery(
      'PRAGMA table_info(${DatabaseConstants.tableTransportVehicles})',
    );
    final names = columns.map((column) => column['name']?.toString()).toSet();
    final orderParts = <String>[];
    if (names.contains(DatabaseConstants.colCreatedAt)) {
      orderParts.add('${DatabaseConstants.colCreatedAt} DESC');
    }
    if (names.contains(DatabaseConstants.colVehicleName)) {
      orderParts.add('${DatabaseConstants.colVehicleName} ASC');
    }
    if (names.contains(DatabaseConstants.colVehicleNumber)) {
      orderParts.add('${DatabaseConstants.colVehicleNumber} ASC');
    }
    return orderParts.isEmpty
        ? '${DatabaseConstants.colId} ASC'
        : orderParts.join(', ');
  }

  Future<int> updateVehicle(TransportVehicle vehicle) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = vehicle.toJson();
    data.remove('id');
    return await db.update(
      DatabaseConstants.tableTransportVehicles,
      data,
      where: 'id = ?',
      whereArgs: [vehicle.id],
    );
  }

  Future<int> deleteVehicle(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableTransportVehicles,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<TransportVehicle?> getVehicleById(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return null;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableTransportVehicles,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return TransportVehicle.fromJson(maps.first);
  }

  // Student Transport Assignment Operations
  Future<int> assignStudentToVehicle(
    int studentId,
    int vehicleId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    final data = {
      'student_id': studentId,
      'vehicle_id': vehicleId,
      'start_date':
          startDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
      if (endDate != null) 'end_date': endDate.toIso8601String(),
      'status': 'active',
    };

    return await db.insert(DatabaseConstants.tableStudentTransport, data);
  }

  Future<int> removeStudentFromTransport(int studentId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableStudentTransport,
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
  }

  Future<List<StudentTransport>> getStudentAssignments({
    int? vehicleId,
    int? studentId,
    String? status,
  }) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    final conditions = <String>[];
    final args = <Object?>[];
    if (vehicleId != null) {
      conditions.add('st.vehicle_id = ?');
      args.add(vehicleId);
    }
    if (studentId != null) {
      conditions.add('st.student_id = ?');
      args.add(studentId);
    }
    if (status != null) {
      conditions.add('st.status = ?');
      args.add(status);
    }
    final whereClause = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';

    // Use JOIN to get student names
    final result = await db.rawQuery('''
      SELECT st.*, s.first_name || ' ' || s.last_name as student_name
      FROM ${DatabaseConstants.tableStudentTransport} st
      LEFT JOIN ${DatabaseConstants.tableStudents} s ON st.student_id = s.id
      $whereClause
      ORDER BY st.start_date DESC
    ''', args);

    return List.generate(
      result.length,
      (i) => StudentTransport.fromJson(result[i]),
    );
  }

  Future<List<Student>> getStudentsByVehicle(int vehicleId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    final result = await db.rawQuery(
      '''
      SELECT s.* FROM ${DatabaseConstants.tableStudents} s
      INNER JOIN ${DatabaseConstants.tableStudentTransport} st ON s.id = st.student_id
      WHERE st.vehicle_id = ? AND st.status = 'active'
      ORDER BY s.first_name ASC
    ''',
      [vehicleId],
    );

    return List.generate(result.length, (i) => Student.fromJson(result[i]));
  }

  Future<int> getVehicleStudentCount(int vehicleId) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${DatabaseConstants.tableStudentTransport} WHERE vehicle_id = ? AND status = ?',
      [vehicleId, 'active'],
    );

    return (result.first['count'] as int?) ?? 0;
  }

  // Vehicle Maintenance Operations
  Future<int> insertMaintenance(VehicleMaintenance maintenance) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    final data = maintenance.toJson();
    data.remove('id');
    return await db.insert(DatabaseConstants.tableVehicleMaintenance, data);
  }

  Future<List<VehicleMaintenance>> getMaintenanceLogs(int vehicleId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableVehicleMaintenance,
      where: 'vehicle_id = ?',
      whereArgs: [vehicleId],
      orderBy: 'maintenance_date DESC',
    );

    return List.generate(
      maps.length,
      (i) => VehicleMaintenance.fromJson(maps[i]),
    );
  }

  Future<int> deleteMaintenance(String id) async {
    final db = await _dbHelper.database;
    if (db == null) return 0;
    return await db.delete(
      DatabaseConstants.tableVehicleMaintenance,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
