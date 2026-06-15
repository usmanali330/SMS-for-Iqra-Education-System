import 'dart:math';
import 'package:sqflite/sqflite.dart';
import 'database_constants.dart';

class DatabaseSeeder {
  static final Random _random = Random();

  static Future<void> seed(Database db) async {
    print("Starting database seeding...");
    
    await _seedUsers(db);
    final teacherIds = await _seedTeachers(db);
    final classIds = await _seedClasses(db, teacherIds);
    await _seedSubjects(db, classIds, teacherIds);
    final parentIds = await _seedParents(db);
    final studentIds = await _seedStudents(db, classIds, parentIds);
    
    await _seedAttendance(db, studentIds, classIds);
    final examIds = await _seedExams(db, classIds);
    await _seedDateSheets(db, examIds);
    await _seedGrades(db);
    await _seedMarksAndResults(db, studentIds, examIds);
    await _seedTimetable(db, classIds, teacherIds);
    await _seedFees(db, studentIds);
    await _seedNotices(db);
    await _seedNotifications(db, studentIds);
    await _seedEvents(db);
    await _seedSettings(db);

    print("Database seeding completed successfully!");
  }

  static Future<void> _seedUsers(Database db) async {
    // Super Admin
    await db.insert(DatabaseConstants.tableUsers, {
      DatabaseConstants.colUserRole: 'super_admin',
      DatabaseConstants.colUserUsername: 'superadmin',
      DatabaseConstants.colUserPassword: 'password123',
      DatabaseConstants.colUserEmail: 'superadmin@school.com',
      DatabaseConstants.colUserPhone: '03001234567',
      DatabaseConstants.colStatus: 1,
      DatabaseConstants.colCreatedAt: DateTime.now().toIso8601String(),
    });

    // School Admins
    for (int i = 1; i <= 3; i++) {
      await db.insert(DatabaseConstants.tableUsers, {
        DatabaseConstants.colUserRole: 'admin',
        DatabaseConstants.colUserUsername: 'admin$i',
        DatabaseConstants.colUserPassword: 'adminpassword$i',
        DatabaseConstants.colUserEmail: 'admin$i@school.com',
        DatabaseConstants.colUserPhone: '0312345678$i',
        DatabaseConstants.colStatus: 1,
        DatabaseConstants.colCreatedAt: DateTime.now().toIso8601String(),
      });
    }
  }

  static Future<List<int>> _seedTeachers(Database db) async {
    List<int> ids = [];
    final designations = ['Senior Teacher', 'Junior Teacher', 'Lecturer', 'Head of Department'];
    final qualifications = ['M.Phil Education', 'M.Sc Mathematics', 'M.A English', 'Ph.D Physics', 'B.Ed'];
    
    for (int i = 1; i <= 20; i++) {
      int id = await db.insert(DatabaseConstants.tableTeachers, {
        DatabaseConstants.colTeacherTeacherId: 'TCH-${1000 + i}',
        DatabaseConstants.colTeacherEmployeeId: 'EMP-${2000 + i}',
        DatabaseConstants.colTeacherName: 'Teacher Name $i',
        DatabaseConstants.colTeacherEmail: 'teacher$i@school.com',
        DatabaseConstants.colTeacherPhone: '0321${1000000 + i}',
        DatabaseConstants.colTeacherQualification: qualifications[_random.nextInt(qualifications.length)],
        DatabaseConstants.colTeacherDesignation: designations[_random.nextInt(designations.length)],
        DatabaseConstants.colTeacherJoiningDate: '2020-0${_random.nextInt(9) + 1}-15',
        DatabaseConstants.colTeacherSalary: 35000.0 + _random.nextInt(30000),
        DatabaseConstants.colTeacherAddress: 'Street $i, Education City',
        DatabaseConstants.colStatus: 1,
      });
      ids.add(id);
    }
    return ids;
  }

  static Future<List<int>> _seedClasses(Database db, List<int> teacherIds) async {
    List<int> ids = [];
    final classNames = [
      'Nursery', 'Prep', 'Class 1', 'Class 2', 'Class 3', 
      'Class 4', 'Class 5', 'Class 6', 'Class 7', 'Class 8', 
      'Class 9', 'Class 10'
    ];

    for (int i = 0; i < classNames.length; i++) {
      int id = await db.insert(DatabaseConstants.tableClasses, {
        DatabaseConstants.colClassName: classNames[i],
        DatabaseConstants.colClassSection: 'A',
        DatabaseConstants.colClassTeacher: 'Teacher Name ${i + 1}',
        DatabaseConstants.colClassRoomNo: 'R-${101 + i}',
        DatabaseConstants.colClassCapacity: 30,
      });
      ids.add(id);
    }
    return ids;
  }

  static Future<void> _seedSubjects(Database db, List<int> classIds, List<int> teacherIds) async {
    final subjects = [
      'English', 'Urdu', 'Mathematics', 'Physics', 'Chemistry', 
      'Biology', 'Computer Science', 'Islamiyat', 'Pakistan Studies', 'General Science'
    ];

    for (var classId in classIds) {
      for (int i = 0; i < subjects.length; i++) {
        await db.insert(DatabaseConstants.tableSubjects, {
          DatabaseConstants.colSubjectCode: 'SUB-${classId}-${i + 1}',
          DatabaseConstants.colSubjectName: subjects[i],
          DatabaseConstants.colSubjectClassId: classId,
          DatabaseConstants.colSubjectTeacherId: teacherIds[_random.nextInt(teacherIds.length)],
          DatabaseConstants.colSubjectTotalMarks: 100,
        });
      }
    }
  }

  static Future<List<int>> _seedParents(Database db) async {
    List<int> ids = [];
    final occupations = ['Engineer', 'Doctor', 'Businessman', 'Teacher', 'Farmer', 'Clerk'];
    
    for (int i = 1; i <= 250; i++) {
      int id = await db.insert(DatabaseConstants.tableParents, {
        DatabaseConstants.colParentParentId: 'PRN-${2000 + i}',
        DatabaseConstants.colParentFatherName: 'Father Name $i',
        DatabaseConstants.colParentMotherName: 'Mother Name $i',
        DatabaseConstants.colParentPhone: '0333${1000000 + i}',
        DatabaseConstants.colParentEmail: 'parent$i@example.com',
        DatabaseConstants.colParentOccupation: occupations[_random.nextInt(occupations.length)],
        DatabaseConstants.colParentAddress: 'House $i, Area Name, City',
        DatabaseConstants.colParentEmergencyContact: '0345${1000000 + i}',
        DatabaseConstants.colStatus: 1,
      });
      ids.add(id);
    }
    return ids;
  }

  static Future<List<int>> _seedStudents(Database db, List<int> classIds, List<int> parentIds) async {
    List<int> ids = [];
    final genders = ['Male', 'Female'];
    final bloodGroups = ['A+', 'B+', 'O+', 'AB+', 'A-', 'B-'];
    
    for (int i = 1; i <= 250; i++) {
      int classId = classIds[i % classIds.length];
      int parentId = parentIds[i - 1];
      
      int id = await db.insert(DatabaseConstants.tableStudents, {
        DatabaseConstants.colStudentStudentId: 'STD-${5000 + i}',
        DatabaseConstants.colStudentAdmissionNo: 'ADM-${8000 + i}',
        DatabaseConstants.colStudentRollNo: '${(i % 30) + 1}',
        DatabaseConstants.colStudentFirstName: 'StudentFirst $i',
        DatabaseConstants.colStudentLastName: 'StudentLast $i',
        DatabaseConstants.colStudentFatherName: 'Father Name $i',
        DatabaseConstants.colStudentGender: genders[_random.nextInt(genders.length)],
        DatabaseConstants.colStudentDOB: '20${_random.nextInt(10) + 10}-05-20',
        DatabaseConstants.colStudentBloodGroup: bloodGroups[_random.nextInt(bloodGroups.length)],
        DatabaseConstants.colStudentClassId: classId,
        DatabaseConstants.colStudentParentId: parentId,
        DatabaseConstants.colStudentAdmissionDate: '2023-03-10',
        DatabaseConstants.colStudentFeeStatus: _random.nextBool() ? 'Paid' : 'Unpaid',
        DatabaseConstants.colStatus: 1,
        DatabaseConstants.colCreatedAt: DateTime.now().toIso8601String(),
      });
      ids.add(id);
    }
    return ids;
  }

  static Future<void> _seedAttendance(Database db, List<int> studentIds, List<int> classIds) async {
    final now = DateTime.now();
    // Seed last 180 days (approx 6 months)
    for (int d = 0; d < 180; d++) {
      final date = now.subtract(Duration(days: d));
      // Skip Sundays
      if (date.weekday == 7) continue;
      
      final dateStr = date.toIso8601String().split('T')[0];
      
      // For performance, we seed all students in chunks or selectively
      // Realistically we can't seed 250 students * 180 days (45,000 records) in one go easily without optimization
      // Let's seed for every student but only for the last 30 days, and for a subset for 6 months
      if (d > 30 && _random.nextDouble() > 0.2) continue;

      for (var studentId in studentIds) {
        // Give each student a fixed probability profile for realism
        double presentProb = 0.85 + (_random.nextDouble() * 0.15); // 85% to 100%
        if (studentId % 10 == 0) presentProb = 0.6 + (_random.nextDouble() * 0.2); // Some poor attendance

        String status;
        double rand = _random.nextDouble();
        if (rand < presentProb) {
          status = 'Present';
        } else if (rand < presentProb + 0.05) {
          status = 'Late';
        } else if (rand < presentProb + 0.1) {
          status = 'Leave';
        } else {
          status = 'Absent';
        }

        await db.insert(DatabaseConstants.tableAttendance, {
          DatabaseConstants.colAttendanceStudentId: studentId,
          DatabaseConstants.colAttendanceClassId: 1 + (studentId % classIds.length),
          DatabaseConstants.colAttendanceDate: dateStr,
          DatabaseConstants.colAttendanceStatus: status,
        });
      }
    }
  }

  static Future<List<int>> _seedExams(Database db, List<int> classIds) async {
    List<int> ids = [];
    final examTypes = ['Monthly Test', 'Mid-Term', 'Final Exam'];
    
    for (var classId in classIds) {
      for (var type in examTypes) {
        int id = await db.insert(DatabaseConstants.tableExams, {
          DatabaseConstants.colExamName: '$type 2023',
          DatabaseConstants.colExamType: type,
          DatabaseConstants.colExamClassId: classId,
          DatabaseConstants.colExamStartDate: '2023-11-01',
          DatabaseConstants.colExamEndDate: '2023-11-15',
          DatabaseConstants.colExamTotalMarks: 100,
          DatabaseConstants.colExamPassingMarks: 40,
        });
        ids.add(id);
      }
    }
    return ids;
  }

  static Future<void> _seedMarksAndResults(Database db, List<int> studentIds, List<int> examIds) async {
    // This is a lot of data, let's seed for a subset of exams or students if needed
    // But requirement says every student.
    
    for (var examId in examIds) {
      // Get class for this exam to get relevant subjects
      final List<Map<String, dynamic>> examData = await db.query(
        DatabaseConstants.tableExams, 
        where: '${DatabaseConstants.colId} = ?', 
        whereArgs: [examId]
      );
      if (examData.isEmpty) continue;
      int classId = examData.first[DatabaseConstants.colExamClassId];

      final List<Map<String, dynamic>> subjects = await db.query(
        DatabaseConstants.tableSubjects, 
        where: '${DatabaseConstants.colSubjectClassId} = ?', 
        whereArgs: [classId]
      );

      final List<Map<String, dynamic>> students = await db.query(
        DatabaseConstants.tableStudents, 
        where: '${DatabaseConstants.colStudentClassId} = ?', 
        whereArgs: [classId]
      );

      for (var student in students) {
        double totalObtained = 0;
        double totalPossible = subjects.length * 100.0;

        for (var subject in subjects) {
          double obtained = 40.0 + _random.nextInt(60); // 40-100
          if (_random.nextDouble() < 0.05) obtained = _random.nextInt(40).toDouble(); // Fail some

          totalObtained += obtained;
          
          String grade = _getGrade(obtained);

          await db.insert(DatabaseConstants.tableMarks, {
            DatabaseConstants.colMarksStudentId: student[DatabaseConstants.colId],
            DatabaseConstants.colMarksExamId: examId,
            DatabaseConstants.colMarksSubjectId: subject[DatabaseConstants.colId],
            DatabaseConstants.colMarksObtainedMarks: obtained,
            DatabaseConstants.colMarksTotalMarks: 100,
            DatabaseConstants.colMarksGrade: grade,
            DatabaseConstants.colMarksRemarks: obtained > 50 ? 'Good' : 'Needs Improvement',
          });
        }

        double percentage = (totalObtained / totalPossible) * 100;
        await db.insert(DatabaseConstants.tableResults, {
          DatabaseConstants.colResultStudentId: student[DatabaseConstants.colId],
          DatabaseConstants.colResultExamId: examId,
          DatabaseConstants.colResultTotalObtained: totalObtained,
          DatabaseConstants.colResultTotalMarks: totalPossible,
          DatabaseConstants.colResultPercentage: percentage,
          DatabaseConstants.colResultGrade: _getGrade(percentage),
          DatabaseConstants.colResultGPA: (percentage / 20) - 1, // Simple GPA logic
          DatabaseConstants.colResultRank: _random.nextInt(30) + 1,
          DatabaseConstants.colResultStatus: percentage >= 40 ? 'Pass' : 'Fail',
        });
      }
    }
  }

  static String _getGrade(double marks) {
    if (marks >= 90) return 'A+';
    if (marks >= 80) return 'A';
    if (marks >= 70) return 'B';
    if (marks >= 60) return 'C';
    if (marks >= 50) return 'D';
    return 'F';
  }

  static Future<void> _seedDateSheets(Database db, List<int> examIds) async {
    for (var examId in examIds) {
      final exams = await db.query(DatabaseConstants.tableExams, where: 'id = ?', whereArgs: [examId]);
      if (exams.isEmpty) continue;
      final classId = exams.first[DatabaseConstants.colExamClassId];
      if (classId == null) continue;

      final subjects = await db.query(DatabaseConstants.tableSubjects, where: 'class_id = ?', whereArgs: [classId]);
      for (int i = 0; i < subjects.length; i++) {
        await db.insert(DatabaseConstants.tableDateSheets, {
          DatabaseConstants.colDateSheetExamId: examId,
          DatabaseConstants.colDateSheetSubjectId: subjects[i]['id'],
          DatabaseConstants.colDateSheetDate: '2024-05-${15 + i}',
          DatabaseConstants.colDateSheetStartTime: '09:00 AM',
          DatabaseConstants.colDateSheetEndTime: '12:00 PM',
          DatabaseConstants.colDateSheetRoomNo: 'Room ${101 + i}',
          DatabaseConstants.colDateSheetInvigilator: 'Teacher ${i + 1}',
        });
      }
    }
  }

  static Future<void> _seedGrades(Database db) async {
    final grades = [
      {'name': 'A+', 'min': 90.0, 'max': 100.0, 'point': 4.0, 'remarks': 'Excellent'},
      {'name': 'A', 'min': 80.0, 'max': 89.9, 'point': 3.7, 'remarks': 'Very Good'},
      {'name': 'B', 'min': 70.0, 'max': 79.9, 'point': 3.3, 'remarks': 'Good'},
      {'name': 'C', 'min': 60.0, 'max': 69.9, 'point': 3.0, 'remarks': 'Fair'},
      {'name': 'D', 'min': 50.0, 'max': 59.9, 'point': 2.0, 'remarks': 'Poor'},
      {'name': 'F', 'min': 0.0, 'max': 49.9, 'point': 0.0, 'remarks': 'Fail'},
    ];

    for (var g in grades) {
      await db.insert(DatabaseConstants.tableGrades, {
        DatabaseConstants.colGradeName: g['name'],
        DatabaseConstants.colGradeMinPercentage: g['min'],
        DatabaseConstants.colGradeMaxPercentage: g['max'],
        DatabaseConstants.colGradePoint: g['point'],
        DatabaseConstants.colGradeRemarks: g['remarks'],
      });
    }
  }

  static Future<void> _seedTimetable(Database db, List<int> classIds, List<int> teacherIds) async {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final startTimes = ['08:00', '08:50', '09:40', '10:50', '11:40', '12:30'];
    final endTimes = ['08:50', '09:40', '10:30', '11:40', '12:30', '01:20'];

    for (var classId in classIds) {
      final List<Map<String, dynamic>> subjects = await db.query(
        DatabaseConstants.tableSubjects, 
        where: '${DatabaseConstants.colSubjectClassId} = ?', 
        whereArgs: [classId]
      );
      if (subjects.isEmpty) continue;

      for (var day in days) {
        for (int p = 0; p < 6; p++) {
          final subject = subjects[_random.nextInt(subjects.length)];
          await db.insert(DatabaseConstants.tableTimetable, {
            DatabaseConstants.colTimetableClassId: classId,
            DatabaseConstants.colTimetableSubjectId: subject[DatabaseConstants.colId],
            DatabaseConstants.colTimetableTeacherId: subject[DatabaseConstants.colSubjectTeacherId],
            DatabaseConstants.colTimetableDay: day,
            DatabaseConstants.colTimetableStartTime: startTimes[p],
            DatabaseConstants.colTimetableEndTime: endTimes[p],
            DatabaseConstants.colTimetableRoomNo: 'R-${100 + classId}',
          });
        }
      }
    }
  }

  static Future<void> _seedFees(Database db, List<int> studentIds) async {
    final types = ['Monthly Tuition Fee', 'Examination Fee', 'Sports Fee', 'Library Fee'];
    final months = ['July', 'August', 'September', 'October', 'November', 'December'];

    for (var studentId in studentIds) {
      for (var month in months) {
        bool isPaid = _random.nextDouble() > 0.2; // 80% paid
        await db.insert(DatabaseConstants.tableFees, {
          DatabaseConstants.colFeeStudentId: studentId,
          DatabaseConstants.colFeeType: 'Tuition Fee - $month',
          DatabaseConstants.colFeeAmount: 2500.0,
          DatabaseConstants.colFeeDueDate: '2023-${months.indexOf(month) + 7}-10',
          DatabaseConstants.colFeePaymentDate: isPaid ? '2023-${months.indexOf(month) + 7}-05' : null,
          DatabaseConstants.colFeePaymentStatus: isPaid ? 'Paid' : 'Pending',
        });
      }
    }
  }

  static Future<void> _seedNotices(Database db) async {
    final categories = ['Academic', 'Sports', 'Administration', 'Examination', 'Events'];
    for (int i = 1; i <= 20; i++) {
      await db.insert(DatabaseConstants.tableNotices, {
        DatabaseConstants.colNoticeTitle: 'Notice Title $i',
        DatabaseConstants.colNoticeDescription: 'This is the detailed description for school notice number $i. Please take note of the important instructions.',
        DatabaseConstants.colNoticeCategory: categories[_random.nextInt(categories.length)],
        DatabaseConstants.colNoticeCreatedBy: 'Admin',
        DatabaseConstants.colNoticeCreatedDate: DateTime.now().subtract(Duration(days: i)).toIso8601String(),
      });
    }
  }

  static Future<void> _seedNotifications(Database db, List<int> studentIds) async {
    for (int i = 1; i <= 50; i++) {
      final categories = ['General', 'Examination', 'Attendance', 'Fees', 'Events', 'Academic', 'Emergency'];
      final targets = ['All', 'Students', 'Teachers', 'Parents'];
      final category = categories[_random.nextInt(categories.length)];
      final target = targets[_random.nextInt(targets.length)];
      final priorities = ['Low', 'Medium', 'High', 'Urgent'];
      final priority = priorities[_random.nextInt(priorities.length)];
      
      await db.insert(DatabaseConstants.tableNotifications, {
        DatabaseConstants.colNotificationTitle: '$category Notification $i',
        DatabaseConstants.colNotificationDescription: 'This is an important $category notification for $target.',
        DatabaseConstants.colNotificationCategory: category,
        DatabaseConstants.colNotificationTargetUsers: target,
        DatabaseConstants.colNotificationPriority: priority,
        DatabaseConstants.colNotificationCreatedBy: 'Admin',
        DatabaseConstants.colNotificationCreatedDate: DateTime.now().subtract(Duration(days: i)).toIso8601String(),
      });
    }
  }

  static Future<void> _seedEvents(Database db) async {
    final eventTitles = [
      'Sports Day', 'Science Exhibition', 'Parent Teacher Meeting', 'Annual Function', 
      'Independence Day Celebration', 'Debate Competition', 'Art Fair', 'Music Fest'
    ];
    for (int i = 1; i <= 20; i++) {
      await db.insert(DatabaseConstants.tableEvents, {
        DatabaseConstants.colEventTitle: eventTitles[i % eventTitles.length],
        DatabaseConstants.colEventDescription: 'Description for ${eventTitles[i % eventTitles.length]} event.',
        DatabaseConstants.colEventDate: DateTime.now().add(Duration(days: i * 7)).toIso8601String().split('T')[0],
        DatabaseConstants.colEventType: 'School Event',
      });
    }
  }

  static Future<void> _seedSettings(Database db) async {
    await db.insert(DatabaseConstants.tableSettings, {
      DatabaseConstants.colSettingsSchoolName: 'Modern Excellence School',
      DatabaseConstants.colSettingsSchoolAddress: '123 Education Road, Knowledge City',
      DatabaseConstants.colSettingsSchoolPhone: '+92 300 0000000',
      DatabaseConstants.colSettingsSchoolEmail: 'info@modernschool.edu',
      DatabaseConstants.colSettingsSchoolWebsite: 'www.modernschool.edu',
      DatabaseConstants.colSettingsPrincipalName: 'Dr. Usman Ali',
      DatabaseConstants.colSettingsSchoolMotto: 'Excellence in Education',
      DatabaseConstants.colSettingsRegistrationNo: 'REG-2024-001',
      DatabaseConstants.colSettingsAcademicSession: '2024-2025',
      DatabaseConstants.colSettingsLogoPath: '',
      DatabaseConstants.colSettingsStampPath: '',
      DatabaseConstants.colSettingsExamPassPercentage: 40,
    });
  }
}
