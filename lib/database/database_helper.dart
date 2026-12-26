import 'dart:async';
import 'dart:io' show Directory, File, Platform;
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'accounting_schema.dart';
import 'fee_ledger_schema.dart';
import 'fee_register_schema.dart';
import 'cashbook_schema.dart';
import 'payroll_schema.dart';
import 'homework_schema.dart';
import 'student_development_schema.dart';
import 'task_inquiry_schema.dart';
import 'admission_schema.dart';
import 'database_constants.dart';
import 'migrations.dart';
import 'database_seeding_system.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database?> get database async {
    if (kIsWeb) {
      debugPrint(
        'âš ï¸ DATABASE INFO: Running on Web. SQLite is not supported. Using null database.',
      );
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
      String path = await getDatabasePath();

      // Ensure directory exists
      final dbFile = File(path);
      if (!await dbFile.parent.exists()) {
        await dbFile.parent.create(recursive: true);
      }

      // Ensure other required directories exist
      await _ensureRequiredDirectories();
      await _backupDatabaseFileBeforeMigration(dbFile);

      // Print database location for DB Browser access
      debugPrint('\n${'=' * 70}');
      debugPrint('ðŸ“ SCHOOL ERP DATABASE LOCATION');
      debugPrint('=' * 70);
      debugPrint('ðŸ“ Path: $path');
      debugPrint('ðŸ’¡ Open this file in DB Browser for SQLite');
      debugPrint('ðŸ“¥ Download: https://sqlitebrowser.org/dl/');
      debugPrint('${'=' * 70}\n');

      final db = await openDatabase(
        path,
        version: DatabaseConstants.dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        onConfigure: _onConfigure,
      );

      // Trigger automatic backup check
      _triggerAutoBackup();

      return db;
    } catch (e) {
      debugPrint('Error initializing database: $e');
      return null;
    }
  }

  Future<void> _ensureRequiredDirectories() async {
    if (kIsWeb) return;
    if (Platform.isWindows) {
      final dirs = [
        'C:\\SchoolERP\\data',
        'C:\\SchoolERP\\backups',
        await getExportDirectory(),
      ];
      for (var path in dirs) {
        final dir = Directory(path);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
      }
    }
  }

  Future<void> _triggerAutoBackup() async {
    // Check if backup is needed for today
    try {
      final now = DateTime.now();
      final dateStr = "${now.year}-${now.month}-${now.day}";

      // Simple check using a file flag or settings.
      // For now, let's just create a backup if it doesn't exist for today.
      final backupDir = Directory(await getBackupDirectory());
      final backupFileName = 'auto_backup_$dateStr.db';
      final backupFile = File(join(backupDir.path, backupFileName));

      if (!await backupFile.exists()) {
        debugPrint('ðŸ•’ Starting automatic daily backup...');
        await backupDatabase(isAuto: true);
      }
    } catch (e) {
      debugPrint('Auto backup error: $e');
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
        ${DatabaseConstants.colStudentMobileNo} TEXT,
        ${DatabaseConstants.colStudentEmail} TEXT,
        ${DatabaseConstants.colStudentAddress} TEXT,
        ${DatabaseConstants.colStudentDobWords} TEXT,
        ${DatabaseConstants.colStudentFormB} TEXT,
        ${DatabaseConstants.colStudentCast} TEXT,
        ${DatabaseConstants.colStudentReligion} TEXT,
        ${DatabaseConstants.colStudentNationality} TEXT,
        ${DatabaseConstants.colStudentWhatsappNo} TEXT,
        ${DatabaseConstants.colStudentGuardianName} TEXT,
        ${DatabaseConstants.colStudentFatherAliveStatus} TEXT,
        ${DatabaseConstants.colStudentFatherOccupation} TEXT,
        ${DatabaseConstants.colStudentFatherNic} TEXT,
        ${DatabaseConstants.colStudentDependentsCount} INTEGER,
        ${DatabaseConstants.colStudentMohalla} TEXT,
        ${DatabaseConstants.colStudentVillage} TEXT,
        ${DatabaseConstants.colStudentPostOffice} TEXT,
        ${DatabaseConstants.colStudentTehsil} TEXT,
        ${DatabaseConstants.colStudentDistrict} TEXT,
        ${DatabaseConstants.colStudentZipCode} TEXT,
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
        ${DatabaseConstants.colResultClassId} INTEGER,
        ${DatabaseConstants.colResultSectionId} INTEGER,
        ${DatabaseConstants.colResultTotalObtained} REAL,
        ${DatabaseConstants.colResultTotalMarks} REAL,
        ${DatabaseConstants.colResultPercentage} REAL,
        ${DatabaseConstants.colResultGrade} TEXT,
        ${DatabaseConstants.colResultGPA} REAL,
        ${DatabaseConstants.colResultRank} INTEGER,
        ${DatabaseConstants.colResultPosition} INTEGER,
        ${DatabaseConstants.colResultStatus} TEXT,
        ${DatabaseConstants.colResultRemarks} TEXT,
        ${DatabaseConstants.colResultUpdatedDate} TEXT,
        FOREIGN KEY (${DatabaseConstants.colResultStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colResultExamId}) REFERENCES ${DatabaseConstants.tableExams} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        UNIQUE (${DatabaseConstants.colResultStudentId}, ${DatabaseConstants.colResultExamId})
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
        ${DatabaseConstants.colTimetableSeason} TEXT DEFAULT 'Summer',
        FOREIGN KEY (${DatabaseConstants.colTimetableClassId}) REFERENCES ${DatabaseConstants.tableClasses} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colTimetableSubjectId}) REFERENCES ${DatabaseConstants.tableSubjects} (${DatabaseConstants.colId}) ON DELETE CASCADE,
        FOREIGN KEY (${DatabaseConstants.colTimetableTeacherId}) REFERENCES ${DatabaseConstants.tableTeachers} (${DatabaseConstants.colId}) ON DELETE SET NULL
      )
    ''');

    await _createSeasonTimetableTables(db);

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
        ${DatabaseConstants.colFeeDiscountAmount} REAL NOT NULL DEFAULT 0,
        ${DatabaseConstants.colFeeVoucherMonth} TEXT,
        FOREIGN KEY (${DatabaseConstants.colFeeStudentId}) REFERENCES ${DatabaseConstants.tableStudents} (${DatabaseConstants.colId}) ON DELETE CASCADE
      )
    ''');

    await AccountingSchema.createTables(db);
    await FeeLedgerSchema.createTables(db);
    await FeeRegisterSchema.createTables(db);
    await CashbookSchema.createTables(db);
    await PayrollSchema.createTables(db);
    await HomeworkSchema.createTables(db);
    await StudentDevelopmentSchema.createTables(db);
    await TaskInquirySchema.createTables(db);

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
        ${DatabaseConstants.colPromotionOldClassId} INTEGER,
        ${DatabaseConstants.colPromotionNewClassId} INTEGER,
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
        ${DatabaseConstants.colSettingsExamPassPercentage} INTEGER DEFAULT 40,
        ${DatabaseConstants.colSettingsConfigurationJson} TEXT NOT NULL DEFAULT '{}'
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
    await db.execute(
      'CREATE INDEX idx_student_class ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentClassId})',
    );
    await db.execute(
      'CREATE INDEX idx_attendance_student ON ${DatabaseConstants.tableAttendance} (${DatabaseConstants.colAttendanceStudentId})',
    );
    await db.execute(
      'CREATE INDEX idx_attendance_date ON ${DatabaseConstants.tableAttendance} (${DatabaseConstants.colAttendanceDate})',
    );
    await db.execute(
      'CREATE INDEX idx_marks_student ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksStudentId})',
    );
    await db.execute(
      'CREATE INDEX idx_marks_exam ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksExamId})',
    );
    await _ensureRelationshipIndexes(db);
    await AdmissionSchema.migrate(db);
    await AdmissionSchema.migrateLifecycle(db);
  }

  Future<void> _createSeasonTimetableTables(DatabaseExecutor db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableSeasonTimetablePeriods} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        season TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        is_break INTEGER NOT NULL DEFAULT 0,
        label TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DatabaseConstants.tableSeasonTimetableCells} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        period_id INTEGER NOT NULL,
        day INTEGER NOT NULL,
        text TEXT NOT NULL DEFAULT '',
        UNIQUE(period_id, day),
        FOREIGN KEY (period_id) REFERENCES ${DatabaseConstants.tableSeasonTimetablePeriods}(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _backupDatabaseFileBeforeMigration(File dbFile) async {
    if (!await dbFile.exists()) return;
    final oldVersion = await _readDatabaseUserVersion(dbFile.path);
    if (oldVersion >= DatabaseConstants.dbVersion) return;
    await _checkpointSqliteFile(dbFile.path);
    await _verifySqliteFile(dbFile.path);
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp =
        '${now.year}${two(now.month)}${two(now.day)}_${two(now.hour)}${two(now.minute)}${two(now.second)}_${now.millisecond.toString().padLeft(3, '0')}';
    final backupPath = join(
      dbFile.parent.path,
      'pre_migration_v${DatabaseConstants.dbVersion}_$stamp.db',
    );
    await dbFile.copy(backupPath);
    try {
      await _verifySqliteFile(backupPath);
      final sourceDocuments = await getStudentDocumentsDirectory();
      final snapshotDocuments = Directory('$backupPath.documents');
      if (await sourceDocuments.exists()) {
        await for (final entity in sourceDocuments.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is! File) continue;
          final relativePath = relative(
            entity.path,
            from: sourceDocuments.path,
          );
          final target = File(join(snapshotDocuments.path, relativePath));
          await target.parent.create(recursive: true);
          await entity.copy(target.path);
        }
      }
    } catch (_) {
      await File(backupPath).delete();
      final docsBackup = Directory('$backupPath.documents');
      if (await docsBackup.exists()) await docsBackup.delete(recursive: true);
      rethrow;
    }
    debugPrint('Verified pre-migration database backup: $backupPath');
  }

  Future<void> _verifySqliteFile(String path) async {
    Database? probe;
    try {
      probe = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(readOnly: true, singleInstance: false),
      );
      final integrity = await probe.rawQuery('PRAGMA integrity_check');
      if (integrity.length != 1 || integrity.first.values.first != 'ok') {
        throw StateError('SQLite integrity_check failed: $integrity');
      }
      final foreignKeys = await probe.rawQuery('PRAGMA foreign_key_check');
      if (foreignKeys.isNotEmpty) {
        throw StateError('SQLite foreign_key_check failed: $foreignKeys');
      }
    } finally {
      await probe?.close();
    }
  }

  Future<void> _checkpointSqliteFile(String path) async {
    Database? probe;
    try {
      probe = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(singleInstance: false),
      );
      await probe.rawQuery('PRAGMA wal_checkpoint(FULL)');
    } finally {
      await probe?.close();
    }
  }

  Future<int> _readDatabaseUserVersion(String path) async {
    Database? probe;
    try {
      probe = await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(readOnly: true, singleInstance: false),
      );
      final rows = await probe.rawQuery('PRAGMA user_version');
      return (rows.first['user_version'] as int?) ?? 0;
    } finally {
      await probe?.close();
    }
  }

  Future<void> _ensureRelationshipIndexes(Database db) async {
    final statements = [
      'CREATE INDEX IF NOT EXISTS idx_student_student_id ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_student_class ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentClassId})',
      'CREATE INDEX IF NOT EXISTS idx_student_parent ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentParentId})',
      'CREATE INDEX IF NOT EXISTS idx_student_section ON ${DatabaseConstants.tableStudents} (${DatabaseConstants.colStudentSectionId})',
      'CREATE INDEX IF NOT EXISTS idx_subject_class ON ${DatabaseConstants.tableSubjects} (${DatabaseConstants.colSubjectClassId})',
      'CREATE INDEX IF NOT EXISTS idx_subject_teacher ON ${DatabaseConstants.tableSubjects} (${DatabaseConstants.colSubjectTeacherId})',
      'CREATE INDEX IF NOT EXISTS idx_exam_class ON ${DatabaseConstants.tableExams} (${DatabaseConstants.colExamClassId})',
      'CREATE INDEX IF NOT EXISTS idx_exam_subject ON ${DatabaseConstants.tableExams} (${DatabaseConstants.colExamSubjectId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_student ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_exam ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksExamId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_subject ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksSubjectId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_exam_subject ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksExamId}, ${DatabaseConstants.colMarksSubjectId})',
      'CREATE INDEX IF NOT EXISTS idx_marks_student_exam_subject ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksStudentId}, ${DatabaseConstants.colMarksExamId}, ${DatabaseConstants.colMarksSubjectId})',
      'CREATE INDEX IF NOT EXISTS idx_results_student ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_results_exam ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultExamId})',
      'CREATE INDEX IF NOT EXISTS idx_results_student_exam ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultStudentId}, ${DatabaseConstants.colResultExamId})',
      'CREATE INDEX IF NOT EXISTS idx_results_exam_class_section ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultExamId}, ${DatabaseConstants.colResultClassId}, ${DatabaseConstants.colResultSectionId})',
      'CREATE INDEX IF NOT EXISTS idx_fees_student ON ${DatabaseConstants.tableFees} (${DatabaseConstants.colFeeStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_payments_student ON ${DatabaseConstants.tablePayments} (${DatabaseConstants.colPaymentStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_payments_fee ON ${DatabaseConstants.tablePayments} (${DatabaseConstants.colPaymentFeeId})',
      'CREATE INDEX IF NOT EXISTS idx_student_transport_student ON ${DatabaseConstants.tableStudentTransport} (${DatabaseConstants.colStudentTransportStudentId})',
      'CREATE INDEX IF NOT EXISTS idx_student_transport_vehicle ON ${DatabaseConstants.tableStudentTransport} (${DatabaseConstants.colStudentTransportVehicleId})',
    ];
    for (final statement in statements) {
      await db.execute(statement);
    }
    try {
      await db.execute(
        'CREATE UNIQUE INDEX IF NOT EXISTS uq_results_student_exam ON ${DatabaseConstants.tableResults} (${DatabaseConstants.colResultStudentId}, ${DatabaseConstants.colResultExamId})',
      );
    } catch (e) {
      debugPrint(
        'Could not create unique result index because existing duplicate rows need manual review: $e',
      );
    }
    try {
      await db.execute(
        'CREATE UNIQUE INDEX IF NOT EXISTS uq_marks_student_exam_subject ON ${DatabaseConstants.tableMarks} (${DatabaseConstants.colMarksStudentId}, ${DatabaseConstants.colMarksExamId}, ${DatabaseConstants.colMarksSubjectId})',
      );
    } catch (e) {
      debugPrint(
        'Could not create unique marks index because existing duplicate rows need manual review: $e',
      );
    }
    await _ensureDuplicatePreventionTriggers(db);
  }

  Future<void> _ensureDuplicatePreventionTriggers(Database db) async {
    final triggerStatements = [
      '''
      CREATE TRIGGER IF NOT EXISTS trg_marks_no_duplicate_insert
      BEFORE INSERT ON ${DatabaseConstants.tableMarks}
      WHEN NEW.${DatabaseConstants.colMarksStudentId} IS NOT NULL
        AND NEW.${DatabaseConstants.colMarksExamId} IS NOT NULL
        AND NEW.${DatabaseConstants.colMarksSubjectId} IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM ${DatabaseConstants.tableMarks}
          WHERE ${DatabaseConstants.colMarksStudentId} = NEW.${DatabaseConstants.colMarksStudentId}
            AND ${DatabaseConstants.colMarksExamId} = NEW.${DatabaseConstants.colMarksExamId}
            AND ${DatabaseConstants.colMarksSubjectId} = NEW.${DatabaseConstants.colMarksSubjectId}
        )
      BEGIN
        SELECT RAISE(ABORT, 'Duplicate marks for student/exam/subject are not allowed');
      END
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_marks_no_duplicate_update
      BEFORE UPDATE ON ${DatabaseConstants.tableMarks}
      WHEN NEW.${DatabaseConstants.colMarksStudentId} IS NOT NULL
        AND NEW.${DatabaseConstants.colMarksExamId} IS NOT NULL
        AND NEW.${DatabaseConstants.colMarksSubjectId} IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM ${DatabaseConstants.tableMarks}
          WHERE ${DatabaseConstants.colId} <> OLD.${DatabaseConstants.colId}
            AND ${DatabaseConstants.colMarksStudentId} = NEW.${DatabaseConstants.colMarksStudentId}
            AND ${DatabaseConstants.colMarksExamId} = NEW.${DatabaseConstants.colMarksExamId}
            AND ${DatabaseConstants.colMarksSubjectId} = NEW.${DatabaseConstants.colMarksSubjectId}
        )
      BEGIN
        SELECT RAISE(ABORT, 'Duplicate marks for student/exam/subject are not allowed');
      END
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_results_no_duplicate_insert
      BEFORE INSERT ON ${DatabaseConstants.tableResults}
      WHEN NEW.${DatabaseConstants.colResultStudentId} IS NOT NULL
        AND NEW.${DatabaseConstants.colResultExamId} IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM ${DatabaseConstants.tableResults}
          WHERE ${DatabaseConstants.colResultStudentId} = NEW.${DatabaseConstants.colResultStudentId}
            AND ${DatabaseConstants.colResultExamId} = NEW.${DatabaseConstants.colResultExamId}
        )
      BEGIN
        SELECT RAISE(ABORT, 'Duplicate result for student/exam is not allowed');
      END
      ''',
      '''
      CREATE TRIGGER IF NOT EXISTS trg_results_no_duplicate_update
      BEFORE UPDATE ON ${DatabaseConstants.tableResults}
      WHEN NEW.${DatabaseConstants.colResultStudentId} IS NOT NULL
        AND NEW.${DatabaseConstants.colResultExamId} IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM ${DatabaseConstants.tableResults}
          WHERE ${DatabaseConstants.colId} <> OLD.${DatabaseConstants.colId}
            AND ${DatabaseConstants.colResultStudentId} = NEW.${DatabaseConstants.colResultStudentId}
            AND ${DatabaseConstants.colResultExamId} = NEW.${DatabaseConstants.colResultExamId}
        )
      BEGIN
        SELECT RAISE(ABORT, 'Duplicate result for student/exam is not allowed');
      END
      ''',
    ];
    for (final statement in triggerStatements) {
      await db.execute(statement);
    }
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
    await DatabaseSeedingSystem.clearDatabase(db);
  }

  // Method to reset database (Clear data and recreate schema)
  // - Drops all tables
  // - Recreates schema via _onCreate
  // - Rebuilds indexes (created in _onCreate)
  // - Leaves all tables empty
  Future<void> resetDatabase() async {
    final db = await database;
    if (db == null) return;

    // Drop all tables + recreate schema.
    // Use the raw Database executor (not Transaction) because _onCreate expects Database.
    await DatabaseSeedingSystem.resetSchemaOnly(db);

    // Recreate schema by re-running onCreate logic.
    await _onCreate(db, DatabaseConstants.dbVersion);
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
          await db.rawQuery('SELECT COUNT(*) FROM $table'),
        );
        stats[table] = count ?? 0;
      }
    } catch (e) {
      debugPrint('Error getting database stats: $e');
    }

    return stats;
  }

  // Method to get database file path
  Future<String> getDatabasePath() async {
    if (kIsWeb) return 'web_database';
    if (Platform.isWindows || Platform.isLinux) {
      final directory = await getApplicationSupportDirectory();
      await directory.create(recursive: true);
      final newPath = join(directory.path, 'school.db');

      // Move the previous Windows database out of the protected install/system
      // area once, while preserving the user's existing school data.
      if (Platform.isWindows) {
        final newFile = File(newPath);
        if (!await newFile.exists()) {
          final legacyLocations = [
            'C:\\SchoolERP\\data\\${DatabaseConstants.dbName}',
            join(
              (await getApplicationDocumentsDirectory()).path,
              DatabaseConstants.dbName,
            ),
          ];
          for (final oldPath in legacyLocations) {
            final oldFile = File(oldPath);
            if (await oldFile.exists()) {
              await oldFile.copy(newPath);
              break;
            }
          }
        }
      }
      return newPath;
    }
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    return join(documentsDirectory.path, DatabaseConstants.dbName);
  }

  Future<String> getBackupDirectory() async {
    if (Platform.isWindows) {
      return 'C:\\SchoolERP\\backups';
    }
    Directory? directory = await getExternalStorageDirectory();
    directory ??= await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<String> getExportDirectory() async {
    if (Platform.isWindows) {
      final directory = await getApplicationDocumentsDirectory();
      return '${directory.path}\\SchoolERP\\exports';
    }
    Directory? directory = await getExternalStorageDirectory();
    directory ??= await getApplicationDocumentsDirectory();
    return directory.path;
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
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    final integrity = await db.rawQuery('PRAGMA integrity_check');
    if (integrity.length != 1 || integrity.first.values.first != 'ok') {
      throw StateError('SQLite integrity_check failed: $integrity');
    }
    final foreignKeys = await db.rawQuery('PRAGMA foreign_key_check');
    if (foreignKeys.isNotEmpty) {
      throw StateError('SQLite foreign_key_check failed: $foreignKeys');
    }
    await Migrations.runMigrations(db, oldVersion, newVersion);
    await _ensureRelationshipIndexes(db);
  }

  // Backup and Restore Methods
  Future<String> backupDatabase({bool isAuto = false}) async {
    if (kIsWeb) return "Backup not supported on Web";
    try {
      String backupDir = await getBackupDirectory();

      final now = DateTime.now();
      final timestamp =
          "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}";

      String prefix = isAuto ? 'auto_backup' : 'manual_backup';
      String backupFileName = '${prefix}_$timestamp.zip';
      String backupPath = join(backupDir, backupFileName);

      String dbPath = await getDatabasePath();
      File dbFile = File(dbPath);

      if (await dbFile.exists()) {
        await _database?.rawQuery('PRAGMA wal_checkpoint(FULL)');
        final archive = Archive();
        final databaseBytes = await dbFile.readAsBytes();
        archive.addFile(
          ArchiveFile(
            DatabaseConstants.dbName,
            databaseBytes.length,
            databaseBytes,
          ),
        );
        final documentsDir = await getStudentDocumentsDirectory();
        archive.addFile(
          ArchiveFile('documents/.backup_marker', 0, Uint8List(0)),
        );
        if (await documentsDir.exists()) {
          await for (final entity in documentsDir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (entity is! File) continue;
            final name = relative(
              entity.path,
              from: documentsDir.path,
            ).replaceAll('\\', '/');
            final bytes = await entity.readAsBytes();
            archive.addFile(
              ArchiveFile('documents/$name', bytes.length, bytes),
            );
          }
        }
        final encoded = ZipEncoder().encode(archive);
        await File(backupPath).writeAsBytes(encoded, flush: true);
        return backupPath;
      }
      return "Database file not found at $dbPath";
    } catch (e) {
      return "Backup failed: $e";
    }
  }

  Future<bool> restoreDatabase(String backupFilePath) async {
    if (kIsWeb) return false;
    try {
      final backupFile = File(backupFilePath);
      if (!await backupFile.exists()) return false;
      final path = await getDatabasePath();
      final stage = await Directory.systemTemp.createTemp('school_restore_');
      try {
        File restoreDb = backupFile;
        var containsDocuments = false;
        if (backupFilePath.toLowerCase().endsWith('.zip')) {
          final archive = ZipDecoder().decodeBytes(
            await backupFile.readAsBytes(),
          );
          ArchiveFile? databaseEntry;
          for (final entry in archive.files) {
            if (!entry.isFile) continue;
            final name = entry.name.replaceAll('\\', '/');
            if (name.startsWith('/') || name.split('/').contains('..')) {
              throw StateError('Backup contains an unsafe path');
            }
            if (name == DatabaseConstants.dbName) {
              databaseEntry = entry;
            } else if (name == 'documents/.backup_marker') {
              containsDocuments = true;
            } else if (name.startsWith('documents/')) {
              containsDocuments = true;
              final relativeName = name.substring('documents/'.length);
              final output = File(join(stage.path, 'documents', relativeName));
              await output.parent.create(recursive: true);
              await output.writeAsBytes(
                entry.content as List<int>,
                flush: true,
              );
            }
          }
          if (databaseEntry == null)
            throw StateError('Backup has no database file');
          restoreDb = File(join(stage.path, DatabaseConstants.dbName));
          await restoreDb.writeAsBytes(
            databaseEntry.content as List<int>,
            flush: true,
          );
        }

        // Validate the selected backup before replacing the live database.
        await _verifySqliteFile(restoreDb.path);
        if (_database != null) {
          await _database!.close();
          _database = null;
        }
        await restoreDb.copy(path);
        if (containsDocuments) {
          final currentDocuments = await getStudentDocumentsDirectory();
          if (await currentDocuments.exists()) {
            await currentDocuments.delete(recursive: true);
          }
          final stagedDocuments = Directory(join(stage.path, 'documents'));
          await stagedDocuments.create(recursive: true);
          await stagedDocuments.rename(currentDocuments.path);
        }
        _database = await _initDatabase();
        return _database != null;
      } finally {
        if (await stage.exists()) await stage.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('Restore error: $e');
      return false;
    }
  }

  Future<Directory> getStudentDocumentsDirectory() async {
    final appDocuments = await getApplicationDocumentsDirectory();
    final directory = Directory(
      join(appDocuments.path, 'SchoolERP', 'documents'),
    );
    if (!await directory.exists()) await directory.create(recursive: true);
    return directory;
  }
}
