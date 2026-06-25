import 'dart:async';
import 'dart:io' show Directory, File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'accounting_schema.dart';
import 'database_constants.dart';
import 'migrations.dart';
import 'database_seeder_enhanced.dart';
import 'database_seeding_system.dart';


class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database?> get database async {
    if (kIsWeb) {
      print('⚠️ DATABASE INFO: Running on Web. SQLite is not supported. Using null database.');
      return null;
    }
    final db = _database;
    if (db != null) return db;
    _database = await _initDatabase();
    return _database;
  }

  Future<Database?> _initDatabase() async {
    if (kIsWeb) return null;
    try {
      Directory documentsDirectory = await getApplicationDocumentsDirectory();
      String path = join(documentsDirectory.path, DatabaseConstants.dbName);
      
      // Print database location for DB Browser access
      print('\n${'=' * 70}');
      print('📁 SCHOOL ERP DATABASE LOCATION');
      print('${'=' * 70}');
      print('📍 Path: $path');
      print('💡 Open this file in DB Browser for SQLite');
      print('📥 Download: https://sqlitebrowser.org/dl/');
      print('${'=' * 70}\n');
      
      return await openDatabase(
        path,
        version: DatabaseConstants.dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        onConfigure: _onConfigure,
      );
    } catch (e) {
      print('Error initializing database: $e');
      return null;
    }
  }

  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _onCreate(Database db, int version) async {
    // Users Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableUsers} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colUserRole} TEXT NOT NULL,
        ${DatabaseConstants.colUserUsername} TEXT NOT NULL UNIQUE,
        ${DatabaseConstants.colUserPassword} TEXT NOT NULL,
        ${DatabaseConstants.colUserEmail} TEXT,
        ${DatabaseConstants.colUserPhone} TEXT,
        ${DatabaseConstants.colStatus} INTEGER DEFAULT 1,
        ${DatabaseConstants.colCreatedAt} TEXT
      )
    ''');

    // Parents Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableParents} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colParentParentId} TEXT UNIQUE,
        ${DatabaseConstants.colParentFatherName} TEXT,
        ${DatabaseConstants.colParentMotherName} TEXT,
        ${DatabaseConstants.colParentPhone} TEXT,
        ${DatabaseConstants.colParentEmail} TEXT,
        ${DatabaseConstants.colParentOccupation} TEXT,
        ${DatabaseConstants.colParentAddress} TEXT,
        ${DatabaseConstants.colParentEmergencyContact} TEXT,
        ${DatabaseConstants.colStatus} INTEGER DEFAULT 1
      )
    ''');

    // Classes Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableClasses} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colClassName} TEXT NOT NULL,
        ${DatabaseConstants.colClassSection} TEXT,
        ${DatabaseConstants.colClassTeacher} TEXT,
        ${DatabaseConstants.colClassRoomNo} TEXT,
        ${DatabaseConstants.colClassCapacity} INTEGER
      )
    ''');

    // Students Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableStudents} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colStudentStudentId} TEXT UNIQUE,
        ${DatabaseConstants.colStudentAdmissionNo} TEXT UNIQUE,
        ${DatabaseConstants.colStudentRollNo} TEXT,
        ${DatabaseConstants.colStudentFirstName} TEXT NOT NULL,
        ${DatabaseConstants.colStudentLastName} TEXT,
        ${DatabaseConstants.colStudentFatherName} TEXT,
        ${DatabaseConstants.colStudentMotherName} TEXT,
        ${DatabaseConstants.colStudentGender} TEXT,
        ${DatabaseConstants.colStudentDOB} TEXT,
        ${DatabaseConstants.colStudentBloodGroup} TEXT,
        ${DatabaseConstants.colStudentPhone} TEXT,
        ${DatabaseConstants.colStudentEmail} TEXT,
        ${DatabaseConstants.colStudentAddress} TEXT,
        ${DatabaseConstants.colStudentClassId} INTEGER,
        ${DatabaseConstants.colStudentSectionId} INTEGER,
        ${DatabaseConstants.colStudentParentId} INTEGER,
        ${DatabaseConstants.colStudentAdmissionDate} TEXT,
        ${DatabaseConstants.colStudentFeeStatus} TEXT,
        ${DatabaseConstants.colStatus} INTEGER DEFAULT 1,
        ${DatabaseConstants.colCreatedAt} TEXT,
        FOREIGN KEY (${DatabaseConstants.colStudentClassId}) REFERENCES ${DatabaseConstants.tableClasses} (${DatabaseConstants.colId}) ON DELETE SET NULL,
        FOREIGN KEY (${DatabaseConstants.colStudentParentId}) REFERENCES ${DatabaseConstants.tableParents} (${DatabaseConstants.colId}) ON DELETE SET NULL
      )
    ''');

    // Teachers Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTeachers} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colTeacherTeacherId} TEXT UNIQUE,
        ${DatabaseConstants.colTeacherEmployeeId} TEXT UNIQUE,
        ${DatabaseConstants.colTeacherName} TEXT NOT NULL,
        ${DatabaseConstants.colTeacherEmail} TEXT,
        ${DatabaseConstants.colTeacherPhone} TEXT,
        ${DatabaseConstants.colTeacherQualification} TEXT,
        ${DatabaseConstants.colTeacherDesignation} TEXT,
        ${DatabaseConstants.colTeacherJoiningDate} TEXT,
        ${DatabaseConstants.colTeacherSalary} REAL,
        ${DatabaseConstants.colTeacherAddress} TEXT,
        ${DatabaseConstants.colStatus} INTEGER DEFAULT 1
      )
    ''');

    // Subjects Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableSubjects} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colSubjectCode} TEXT UNIQUE,
        ${DatabaseConstants.colSubjectName} TEXT NOT NULL,
        ${DatabaseConstants.colSubjectClassId} INTEGER,
        ${DatabaseConstants.colSubjectTeacherId} INTEGER,
        ${DatabaseConstants.colSubjectTotalMarks} INTEGER,
        FOREIGN KEY (${DatabaseConstants.colSubjectClassId}) REFERENCES ${DatabaseConstants.tableClasses} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colSubjectTeacherId}) REFERENCES ${DatabaseConstants.tableTeachers} (${DatabaseConstants.colId}) ON DELETE SET NULL
      )
    ''');

    // Attendance Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableAttendance} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colAttendanceStudentId} INTEGER,
        ${DatabaseConstants.colAttendanceClassId} INTEGER,
        ${DatabaseConstants.colAttendanceDate} TEXT,
        ${DatabaseConstants.colAttendanceStatus} TEXT,
        FOREIGN KEY (${DatabaseConstants.colAttendanceStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colAttendanceClassId}) REFERENCES ${DatabaseConstants.tableClasses} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // Exams Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableExams} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colExamName} TEXT NOT NULL,
        ${DatabaseConstants.colExamType} TEXT,
        ${DatabaseConstants.colExamClassId} INTEGER,
        ${DatabaseConstants.colExamSubjectId} INTEGER,
        ${DatabaseConstants.colExamStartDate} TEXT,
        ${DatabaseConstants.colExamEndDate} TEXT,
        ${DatabaseConstants.colExamTotalMarks} INTEGER,
        ${DatabaseConstants.colExamPassingMarks} INTEGER,
        FOREIGN KEY (${DatabaseConstants.colExamClassId}) REFERENCES ${DatabaseConstants.tableClasses} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colExamSubjectId}) REFERENCES ${DatabaseConstants.tableSubjects} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // Date Sheets Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableDateSheets} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colDateSheetExamId} INTEGER,
        ${DatabaseConstants.colDateSheetSubjectId} INTEGER,
        ${DatabaseConstants.colDateSheetDate} TEXT,
        ${DatabaseConstants.colDateSheetStartTime} TEXT,
        ${DatabaseConstants.colDateSheetEndTime} TEXT,
        ${DatabaseConstants.colDateSheetRoomNo} TEXT,
        ${DatabaseConstants.colDateSheetInvigilator} TEXT,
        FOREIGN KEY (${DatabaseConstants.colDateSheetExamId}) REFERENCES ${DatabaseConstants.tableExams} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colDateSheetSubjectId}) REFERENCES ${DatabaseConstants.tableSubjects} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // Grades Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableGrades} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colGradeName} TEXT NOT NULL,
        ${DatabaseConstants.colGradeMinPercentage} REAL,
        ${DatabaseConstants.colGradeMaxPercentage} REAL,
        ${DatabaseConstants.colGradePoint} REAL,
        ${DatabaseConstants.colGradeRemarks} TEXT
      )
    ''');

    // Exam Eligibility Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableExamEligibility} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colEligibilityExamId} INTEGER,
        ${DatabaseConstants.colEligibilityStudentId} INTEGER,
        ${DatabaseConstants.colEligibilityIsEligible} INTEGER DEFAULT 1,
        ${DatabaseConstants.colEligibilityReason} TEXT,
        FOREIGN KEY (${DatabaseConstants.colEligibilityExamId}) REFERENCES ${DatabaseConstants.tableExams} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colEligibilityStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        UNIQUE(${DatabaseConstants.colEligibilityExamId}, ${DatabaseConstants.colEligibilityStudentId})
      )
    ''');

    // Marks Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableMarks} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colMarksStudentId} INTEGER,
        ${DatabaseConstants.colMarksExamId} INTEGER,
        ${DatabaseConstants.colMarksSubjectId} INTEGER,
        ${DatabaseConstants.colMarksObtainedMarks} REAL,
        ${DatabaseConstants.colMarksTotalMarks} REAL,
        ${DatabaseConstants.colMarksGrade} TEXT,
        ${DatabaseConstants.colMarksRemarks} TEXT,
        FOREIGN KEY (${DatabaseConstants.colMarksStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colMarksExamId}) REFERENCES ${DatabaseConstants.tableExams} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colMarksSubjectId}) REFERENCES ${DatabaseConstants.tableSubjects} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // Results Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableResults} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colResultStudentId} INTEGER,
        ${DatabaseConstants.colResultExamId} INTEGER,
        ${DatabaseConstants.colResultTotalObtained} REAL,
        ${DatabaseConstants.colResultTotalMarks} REAL,
        ${DatabaseConstants.colResultPercentage} REAL,
        ${DatabaseConstants.colResultGrade} TEXT,
        ${DatabaseConstants.colResultGPA} REAL,
        ${DatabaseConstants.colResultRank} INTEGER,
        ${DatabaseConstants.colResultStatus} TEXT,
        FOREIGN KEY (${DatabaseConstants.colResultStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colResultExamId}) REFERENCES ${DatabaseConstants.tableExams} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // Timetable Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTimetable} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colTimetableClassId} INTEGER,
        ${DatabaseConstants.colTimetableSubjectId} INTEGER,
        ${DatabaseConstants.colTimetableTeacherId} INTEGER,
        ${DatabaseConstants.colTimetableDay} TEXT,
        ${DatabaseConstants.colTimetableStartTime} TEXT,
        ${DatabaseConstants.colTimetableEndTime} TEXT,
        ${DatabaseConstants.colTimetableRoomNo} TEXT,
        FOREIGN KEY (${DatabaseConstants.colTimetableClassId}) REFERENCES ${DatabaseConstants.tableClasses} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colTimetableSubjectId}) REFERENCES ${DatabaseConstants.tableSubjects} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colTimetableTeacherId}) REFERENCES ${DatabaseConstants.tableTeachers} (${DatabaseConstants.colId}) ON DELETE SET NULL
      )
    ''');

    // Fees Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableFees} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colFeeStudentId} INTEGER,
        ${DatabaseConstants.colFeeType} TEXT,
        ${DatabaseConstants.colFeeAmount} REAL,
        ${DatabaseConstants.colFeeDueDate} TEXT,
        ${DatabaseConstants.colFeePaymentDate} TEXT,
        ${DatabaseConstants.colFeePaymentStatus} TEXT,
        FOREIGN KEY (${DatabaseConstants.colFeeStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    await AccountingSchema.createTables(db);

    // Notices Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableNotices} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colNoticeTitle} TEXT,
        ${DatabaseConstants.colNoticeDescription} TEXT,
        ${DatabaseConstants.colNoticeCategory} TEXT,
        ${DatabaseConstants.colNoticeCreatedBy} TEXT,
        ${DatabaseConstants.colNoticeCreatedDate} TEXT
      )
    ''');

    // Notifications Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableNotifications} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colNotificationTitle} TEXT,
        ${DatabaseConstants.colNotificationDescription} TEXT,
        ${DatabaseConstants.colNotificationCategory} TEXT,
        ${DatabaseConstants.colNotificationTargetUsers} TEXT,
        ${DatabaseConstants.colNotificationPriority} TEXT,
        ${DatabaseConstants.colNotificationExpiryDate} TEXT,
        ${DatabaseConstants.colNotificationCreatedBy} TEXT,
        ${DatabaseConstants.colNotificationCreatedDate} TEXT
      )
    ''');

    // Notification Reads Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableNotificationReads} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colReadNotificationId} INTEGER,
        ${DatabaseConstants.colReadUserId} TEXT,
        ${DatabaseConstants.colReadDate} TEXT
      )
    ''');

    // Reminders Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableReminders} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colReminderTitle} TEXT,
        ${DatabaseConstants.colReminderDescription} TEXT,
        ${DatabaseConstants.colReminderDate} TEXT,
        ${DatabaseConstants.colReminderTime} TEXT,
        ${DatabaseConstants.colReminderType} TEXT,
        ${DatabaseConstants.colReminderPriority} TEXT,
        ${DatabaseConstants.colReminderAssignedUser} TEXT,
        ${DatabaseConstants.colReminderIsCompleted} INTEGER DEFAULT 0,
        ${DatabaseConstants.colCreatedAt} TEXT
      )
    ''');

    // Promotions Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tablePromotions} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colPromotionStudentId} INTEGER,
        ${DatabaseConstants.colPromotionOldClass} TEXT,
        ${DatabaseConstants.colPromotionNewClass} TEXT,
        ${DatabaseConstants.colPromotionDate} TEXT,
        ${DatabaseConstants.colPromotionBy} TEXT,
        FOREIGN KEY (${DatabaseConstants.colPromotionStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // Events Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableEvents} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colEventTitle} TEXT,
        ${DatabaseConstants.colEventDescription} TEXT,
        ${DatabaseConstants.colEventDate} TEXT,
        ${DatabaseConstants.colEventType} TEXT
      )
    ''');

    // Settings Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableSettings} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colSettingsSchoolName} TEXT,
        ${DatabaseConstants.colSettingsSchoolAddress} TEXT,
        ${DatabaseConstants.colSettingsSchoolPhone} TEXT,
        ${DatabaseConstants.colSettingsSchoolEmail} TEXT,
        ${DatabaseConstants.colSettingsSchoolWebsite} TEXT,
        ${DatabaseConstants.colSettingsPrincipalName} TEXT,
        ${DatabaseConstants.colSettingsSchoolMotto} TEXT,
        ${DatabaseConstants.colSettingsRegistrationNo} TEXT,
        ${DatabaseConstants.colSettingsAcademicSession} TEXT,
        ${DatabaseConstants.colSettingsLogoPath} TEXT,
        ${DatabaseConstants.colSettingsStampPath} TEXT,
        ${DatabaseConstants.colSettingsExamPassPercentage} INTEGER DEFAULT 40
      )
    ''');

    // Library Books Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableLibraryBooks} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colBookTitle} TEXT NOT NULL,
        ${DatabaseConstants.colBookAuthor} TEXT,
        ${DatabaseConstants.colBookISBN} TEXT UNIQUE,
        ${DatabaseConstants.colBookQuantity} INTEGER DEFAULT 0,
        ${DatabaseConstants.colBookAvailableQuantity} INTEGER DEFAULT 0,
        ${DatabaseConstants.colBookCategory} TEXT,
        ${DatabaseConstants.colBookCreatedAt} TEXT
      )
    ''');

    // Book Issues Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableBookIssues} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colIssueBookId} INTEGER,
        ${DatabaseConstants.colIssueStudentId} INTEGER,
        ${DatabaseConstants.colIssueStudentName} TEXT,
        ${DatabaseConstants.colIssueDate} TEXT,
        ${DatabaseConstants.colIssueDueDate} TEXT,
        ${DatabaseConstants.colIssueReturnDate} TEXT,
        ${DatabaseConstants.colIssueStatus} TEXT DEFAULT 'issued',
        ${DatabaseConstants.colIssueFine} REAL DEFAULT 0,
        FOREIGN KEY (${DatabaseConstants.colIssueBookId}) REFERENCES ${DatabaseConstants.tableLibraryBooks} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colIssueStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE SET NULL
      )
    ''');

    // Transport Vehicles Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableTransportVehicles} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colVehicleNumber} TEXT UNIQUE NOT NULL,
        ${DatabaseConstants.colVehicleName} TEXT,
        ${DatabaseConstants.colVehicleType} TEXT,
        ${DatabaseConstants.colVehicleDriverName} TEXT,
        ${DatabaseConstants.colVehicleDriverPhone} TEXT,
        ${DatabaseConstants.colVehicleCapacity} INTEGER,
        ${DatabaseConstants.colVehicleRoute} TEXT,
        ${DatabaseConstants.colVehicleStatus} TEXT DEFAULT 'active'
      )
    ''');

    // Student Transport Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableStudentTransport} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colStudentTransportStudentId} INTEGER,
        ${DatabaseConstants.colStudentTransportVehicleId} INTEGER,
        ${DatabaseConstants.colStudentTransportStartDate} TEXT,
        ${DatabaseConstants.colStudentTransportEndDate} TEXT,
        ${DatabaseConstants.colStudentTransportStatus} TEXT DEFAULT 'active',
        FOREIGN KEY (${DatabaseConstants.colStudentTransportStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colStudentTransportVehicleId}) REFERENCES ${DatabaseConstants.tableTransportVehicles} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        UNIQUE(${DatabaseConstants.colStudentTransportStudentId}, ${DatabaseConstants.colStudentTransportVehicleId})
      )
    ''');

    // Vehicle Maintenance Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableVehicleMaintenance} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colMaintenanceVehicleId} INTEGER,
        ${DatabaseConstants.colMaintenanceDate} TEXT,
        ${DatabaseConstants.colMaintenanceType} TEXT,
        ${DatabaseConstants.colMaintenanceCost} REAL,
        ${DatabaseConstants.colMaintenanceDescription} TEXT,
        ${DatabaseConstants.colMaintenancePerformedBy} TEXT,
        FOREIGN KEY (${DatabaseConstants.colMaintenanceVehicleId}) REFERENCES ${DatabaseConstants.tableTransportVehicles} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // Hostels Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableHostels} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colHostelName} TEXT NOT NULL,
        ${DatabaseConstants.colHostelType} TEXT,
        ${DatabaseConstants.colHostelAddress} TEXT,
        ${DatabaseConstants.colHostelWardenName} TEXT,
        ${DatabaseConstants.colHostelWardenPhone} TEXT,
        ${DatabaseConstants.colHostelTotalRooms} INTEGER,
        ${DatabaseConstants.colStatus} TEXT DEFAULT 'active',
        ${DatabaseConstants.colCreatedAt} TEXT
      )
    ''');

    // Hostel Rooms Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableHostelRooms} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colRoomHostelId} INTEGER,
        ${DatabaseConstants.colRoomNumber} TEXT NOT NULL,
        ${DatabaseConstants.colRoomType} TEXT,
        ${DatabaseConstants.colRoomCapacity} INTEGER,
        ${DatabaseConstants.colRoomOccupiedBeds} INTEGER DEFAULT 0,
        ${DatabaseConstants.colRoomFeePerMonth} REAL,
        ${DatabaseConstants.colStatus} TEXT DEFAULT 'available',
        FOREIGN KEY (${DatabaseConstants.colRoomHostelId}) REFERENCES ${DatabaseConstants.tableHostels} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    // Student Hostel Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tableStudentHostel} (
        ${DatabaseConstants.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DatabaseConstants.colStudentHostelStudentId} INTEGER,
        ${DatabaseConstants.colStudentHostelRoomId} INTEGER,
        ${DatabaseConstants.colStudentHostelStartDate} TEXT,
        ${DatabaseConstants.colStudentHostelEndDate} TEXT,
        ${DatabaseConstants.colStatus} TEXT DEFAULT 'active',
        FOREIGN KEY (${DatabaseConstants.colStudentHostelStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colStudentHostelRoomId}) REFERENCES ${DatabaseConstants.tableHostelRooms} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        UNIQUE(${DatabaseConstants.colStudentHostelStudentId}, ${DatabaseConstants.colStudentHostelRoomId})
      )
    ''');

    // Creating Indexes for performance
    await db.execute('CREATE INDEX idx_student_class ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentClassId})');
    await db.execute('CREATE INDEX idx_attendance_student ON ${DatabaseConstants.tableAttendance} (${DatabaseConstants.colAttendanceStudentId})');
    await db.execute('CREATE INDEX idx_attendance_date ON ${DatabaseConstants.tableAttendance} (${DatabaseConstants.colAttendanceDate})');
    await db.execute('CREATE INDEX idx_marks_student ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksStudentId})');
    await db.execute('CREATE INDEX idx_marks_exam ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksExamId})');

    // Seed initial data using enhanced seeder
    await DatabaseSeederEnhanced.seed(db);
  }

  // Method to clear all data from all tables (schema intact)
  // - Includes best-effort integrity cleanup (dedupe/orphan invalid rows)
  // - Then deletes all records in FK-safe order
  Future<void> clearDatabase() async {
    final db = await database;
    if (db == null) return;
    // 1) Cleanup invalid/duplicate/orphan records without changing schema
    await DatabaseSeedingSystem.clearDatabaseData(db);
    // 2) Clear all rows (schema intact)
    await DatabaseSeederEnhanced.clearDatabase(db);
  }


  // Method to reset database (Clear data and recreate schema)
  // - Drops all tables
  // - Recreates schema via _onCreate
  // - Rebuilds indexes (created in _onCreate)
  // - Restores default settings through seeding
  Future<void> resetDatabase() async {
    final db = await database;
    if (db == null) return;

    // Drop all tables + recreate schema.
    // Use the raw Database executor (not Transaction) because _onCreate expects Database.
    await DatabaseSeedingSystem.resetSchemaOnly(db);

    // Recreate schema by re-running onCreate logic (includes seeding).
    await _onCreate(db, DatabaseConstants.dbVersion);
  }

  /// New API: seedDatabase()
  /// Keeps old seedDemoData() for compatibility.
  Future<void> seedDatabase({bool force = false}) async {
    final db = await database;
    if (db == null) return;
    await DatabaseSeederEnhanced.seed(db, force: force);
  }

  // Method to seed demo data (backwards compatible)
  Future<void> seedDemoData() async {
    await seedDatabase();
  }


  // Method to get database statistics
  Future<Map<String, int>> getDatabaseStats() async {
    if (kIsWeb) return {};
    final db = await database;
    if (db == null) return {};
    Map<String, int> stats = {};
    
    try {
      final tables = [
        DatabaseConstants.tableUsers,
        DatabaseConstants.tableTeachers,
        DatabaseConstants.tableParents,
        DatabaseConstants.tableStudents,
        DatabaseConstants.tableClasses,
        DatabaseConstants.tableSubjects,
        DatabaseConstants.tableAttendance,
        DatabaseConstants.tableExams,
        DatabaseConstants.tableMarks,
        DatabaseConstants.tableResults,
        DatabaseConstants.tableTimetable,
        DatabaseConstants.tableFees,
        DatabaseConstants.tablePayments,
        DatabaseConstants.tableSalaryPayouts,
        DatabaseConstants.tableWarningLetters,
        DatabaseConstants.tableNotices,
        DatabaseConstants.tableNotifications,
        DatabaseConstants.tableEvents,
        DatabaseConstants.tableSettings,
      ];

      for (var table in tables) {
        final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $table')
        );
        stats[table] = count ?? 0;
      }
    } catch (e) {
      print('Error getting database stats: $e');
    }
    
    return stats;
  }

  // Method to get database file path
  Future<String> getDatabasePath() async {
    if (kIsWeb) return 'web_database';
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    return join(documentsDirectory.path, DatabaseConstants.dbName);
  }

  // Method to get database file size
  Future<int> getDatabaseSize() async {
    if (kIsWeb) return 0;
    String path = await getDatabasePath();
    File dbFile = File(path);
    if (await dbFile.exists()) {
      return await dbFile.length();
    }
    return 0;
  }

  // Method to get detailed database information
  Future<Map<String, dynamic>> getDatabaseInfo() async {
    if (kIsWeb) {
      return {
        'path': 'Web Browser Storage',
        'size': 0,
        'sizeFormatted': '0 B',
        'total_tables': 0,
        'total_records': 0,
        'tables': {},
      };
    }
    final db = await database;
    final stats = await getDatabaseStats();
    final size = await getDatabaseSize();
    final path = await getDatabasePath();
    
    int totalRecords = stats.values.fold(0, (sum, count) => sum + count);
    
    return {
      'path': path,
      'size': size,
      'sizeFormatted': _formatBytes(size),
      'total_tables': stats.length,
      'total_records': totalRecords,
      'tables': stats,
    };
  }

  // Helper to format bytes
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    await Migrations.runMigrations(db, oldVersion, newVersion);
  }

  // Backup and Restore Methods
  Future<String> backupDatabase() async {
    if (kIsWeb) return "Backup not supported on Web";
    try {
      Directory? directory = await getExternalStorageDirectory();
      if (directory == null) {
        directory = await getApplicationDocumentsDirectory();
      }
      
      String backupPath = join(directory.path, 'school_erp_backup_${DateTime.now().millisecondsSinceEpoch}.db');
      
      Directory documentsDirectory = await getApplicationDocumentsDirectory();
      String path = join(documentsDirectory.path, DatabaseConstants.dbName);
      
      File dbFile = File(path);
      if (await dbFile.exists()) {
        await dbFile.copy(backupPath);
        return backupPath;
      }
      return "Database file not found";
    } catch (e) {
      return "Backup failed: $e";
    }
  }

  Future<bool> restoreDatabase(String backupFilePath) async {
    if (kIsWeb) return false;
    try {
      Directory documentsDirectory = await getApplicationDocumentsDirectory();
      String path = join(documentsDirectory.path, DatabaseConstants.dbName);
      
      File backupFile = File(backupFilePath);
      if (await backupFile.exists()) {
        if (_database != null) {
          await _database!.close();
          _database = null;
        }
        await backupFile.copy(path);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
