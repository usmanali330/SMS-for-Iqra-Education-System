import '../database/database_helper.dart';
import '../database/database_constants.dart';
import '../models/hostel_model.dart';
import 'package:sqflite/sqflite.dart';

class HostelRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Hostel CRUD
  Future<int> insertHostel(Hostel hostel) async {
    final db = await _dbHelper.database;
    if (db == null) return -1;
    return await db.insert(
      DatabaseConstants.tableHostels,
      hostel.toJson()..remove('id'),
    );
  }

  Future<List<Hostel>> getAllHostels() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableHostels);
    return List.generate(maps.length, (i) => Hostel.fromJson(maps[i]));
  }

  Future<int> updateHostel(Hostel hostel) async {
    final db = await _dbHelper.database;
    if (db == null) return -1;
    return await db.update(
      DatabaseConstants.tableHostels,
      hostel.toJson(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [hostel.id],
    );
  }

  Future<int> deleteHostel(int id) async {
    final db = await _dbHelper.database;
    if (db == null) return -1;
    return await db.delete(
      DatabaseConstants.tableHostels,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
  }

  // Room CRUD
  Future<int> insertRoom(HostelRoom room) async {
    final db = await _dbHelper.database;
    if (db == null) return -1;
    return await db.insert(
      DatabaseConstants.tableHostelRooms,
      room.toJson()..remove('id'),
    );
  }

  Future<List<HostelRoom>> getRoomsByHostel(int hostelId) async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableHostelRooms,
      where: '${DatabaseConstants.colRoomHostelId} = ?',
      whereArgs: [hostelId],
    );
    return List.generate(maps.length, (i) => HostelRoom.fromJson(maps[i]));
  }

  Future<List<HostelRoom>> getAllRooms() async {
    final db = await _dbHelper.database;
    if (db == null) return [];
    final List<Map<String, dynamic>> maps = await db.query(DatabaseConstants.tableHostelRooms);
    return List.generate(maps.length, (i) => HostelRoom.fromJson(maps[i]));
  }

  Future<int> updateRoom(HostelRoom room) async {
    final db = await _dbHelper.database;
    if (db == null) return -1;
    return await db.update(
      DatabaseConstants.tableHostelRooms,
      room.toJson(),
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [room.id],
    );
  }

  // Student Hostel Assignment
  Future<int> assignStudentToRoom(StudentHostelAssignment assignment) async {
    final db = await _dbHelper.database;
    if (db == null) return -1;

    return await db.transaction((txn) async {
      // 1. Insert assignment
      int id = await txn.insert(
        DatabaseConstants.tableStudentHostel,
        assignment.toJson()..remove('id'),
      );

      // 2. Update room occupied beds
      await txn.execute('''
        UPDATE ${DatabaseConstants.tableHostelRooms}
        SET ${DatabaseConstants.colRoomOccupiedBeds} = ${DatabaseConstants.colRoomOccupiedBeds} + 1
        WHERE ${DatabaseConstants.colId} = ?
      ''', [assignment.roomId]);

      return id;
    });
  }

  Future<List<StudentHostelAssignment>> getStudentAssignments() async {
    final db = await _dbHelper.database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT sh.*, 
             s.${DatabaseConstants.colStudentFirstName} || ' ' || s.${DatabaseConstants.colStudentLastName} as student_name,
             hr.${DatabaseConstants.colRoomNumber},
             h.${DatabaseConstants.colHostelName}
      FROM ${DatabaseConstants.tableStudentHostel} sh
      JOIN ${DatabaseConstants.tableStudents} s ON sh.${DatabaseConstants.colStudentHostelStudentId} = s.${DatabaseConstants.colId}
      JOIN ${DatabaseConstants.tableHostelRooms} hr ON sh.${DatabaseConstants.colStudentHostelRoomId} = hr.${DatabaseConstants.colId}
      JOIN ${DatabaseConstants.tableHostels} h ON hr.${DatabaseConstants.colRoomHostelId} = h.${DatabaseConstants.colId}
    ''');

    return List.generate(maps.length, (i) => StudentHostelAssignment.fromJson(maps[i]));
  }

  Future<int> removeStudentFromRoom(int assignmentId, int roomId) async {
    final db = await _dbHelper.database;
    if (db == null) return -1;

    return await db.transaction((txn) async {
      // 1. Delete assignment
      int count = await txn.delete(
        DatabaseConstants.tableStudentHostel,
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [assignmentId],
      );

      // 2. Update room occupied beds
      await txn.execute('''
        UPDATE ${DatabaseConstants.tableHostelRooms}
        SET ${DatabaseConstants.colRoomOccupiedBeds} = ${DatabaseConstants.colRoomOccupiedBeds} - 1
        WHERE ${DatabaseConstants.colId} = ?
      ''', [roomId]);

      return count;
    });
  }
}
