import 'package:sqflite/sqflite.dart';
import 'database_constants.dart';

class DatabaseSeeder {
  static Future<void> seed(Database db) async {
    // Seed Users
    await db.insert(DatabaseConstants.tableUsers, {
      DatabaseConstants.colUserRole: 'admin',
      DatabaseConstants.colUserUsername: 'admin',
      DatabaseConstants.colUserPassword: 'admin123', // In a real app, use hashing
      DatabaseConstants.colUserEmail: 'admin@school.com',
      DatabaseConstants.colUserPhone: '1234567890',
      DatabaseConstants.colStatus: 1,
      DatabaseConstants.colCreatedAt: DateTime.now().toIso8601String(),
    });

    // Seed Classes
    int classId = await db.insert(DatabaseConstants.tableClasses, {
      DatabaseConstants.colClassName: 'Grade 10',
      DatabaseConstants.colClassSection: 'A',
      DatabaseConstants.colClassTeacher: 'John Doe',
      DatabaseConstants.colClassRoomNo: '101',
      DatabaseConstants.colClassCapacity: 30,
    });

    // Seed Parents
    int parentId = await db.insert(DatabaseConstants.tableParents, {
      DatabaseConstants.colParentParentId: 'P001',
      DatabaseConstants.colParentFatherName: 'Robert Smith',
      DatabaseConstants.colParentMotherName: 'Mary Smith',
      DatabaseConstants.colParentPhone: '0987654321',
      DatabaseConstants.colParentEmail: 'robert@example.com',
      DatabaseConstants.colParentAddress: '123 Main St',
      DatabaseConstants.colStatus: 1,
    });

    // Seed Students
    await db.insert(DatabaseConstants.tableStudents, {
      DatabaseConstants.colStudentStudentId: 'S001',
      DatabaseConstants.colStudentAdmissionNo: 'ADM001',
      DatabaseConstants.colStudentRollNo: '1',
      DatabaseConstants.colStudentFirstName: 'James',
      DatabaseConstants.colStudentLastName: 'Smith',
      DatabaseConstants.colStudentFatherName: 'Robert Smith',
      DatabaseConstants.colStudentGender: 'Male',
      DatabaseConstants.colStudentDOB: '2008-05-15',
      DatabaseConstants.colStudentClassId: classId,
      DatabaseConstants.colStudentParentId: parentId,
      DatabaseConstants.colStudentAdmissionDate: DateTime.now().toIso8601String(),
      DatabaseConstants.colStudentFeeStatus: 'Paid',
      DatabaseConstants.colStatus: 1,
      DatabaseConstants.colCreatedAt: DateTime.now().toIso8601String(),
    });

    // Seed Teachers
    await db.insert(DatabaseConstants.tableTeachers, {
      DatabaseConstants.colTeacherTeacherId: 'T001',
      DatabaseConstants.colTeacherEmployeeId: 'EMP001',
      DatabaseConstants.colTeacherName: 'John Doe',
      DatabaseConstants.colTeacherEmail: 'john@school.com',
      DatabaseConstants.colTeacherPhone: '555-0101',
      DatabaseConstants.colTeacherQualification: 'M.Sc Mathematics',
      DatabaseConstants.colTeacherDesignation: 'Senior Teacher',
      DatabaseConstants.colTeacherJoiningDate: '2020-01-10',
      DatabaseConstants.colTeacherSalary: 50000.0,
      DatabaseConstants.colTeacherAddress: '456 Oak Ave',
      DatabaseConstants.colStatus: 1,
    });
    
    print("Database seeded successfully!");
  }
}
