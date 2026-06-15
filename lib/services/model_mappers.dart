import '../models/class_model.dart';
import '../models/models.dart';
import '../models/settings_model.dart';
import '../models/student_model.dart';
import '../models/subject_model.dart';
import '../models/teacher_model.dart';

extension StudentModelMapper on StudentModel {
  Student toPortalStudent({String classLabel = ''}) {
    return Student(
      id: id?.toString() ?? studentId ?? '',
      name: lastName == null || lastName!.isEmpty
          ? firstName
          : '$firstName $lastName',
      email: email ?? '',
      phone: phone ?? '',
      rollNumber: rollNo ?? '',
      className: classLabel.isNotEmpty ? classLabel : (classId?.toString() ?? ''),
      section: '',
      classId: classId,
      sectionId: sectionId,
      parentName: fatherName,
      gender: gender,
      dateOfBirth: DateTime.tryParse(dateOfBirth ?? ''),
      admissionDate: DateTime.tryParse(admissionDate ?? '') ?? DateTime.now(),
      address: address,
      feeStatus: feeStatus ?? 'Pending',
    );
  }
}

extension TeacherModelMapper on TeacherModel {
  Teacher toPortalTeacher() {
    return Teacher(
      id: id?.toString() ?? teacherId ?? '',
      name: name,
      email: email ?? '',
      phone: phone ?? '',
      subject: designation,
      qualification: qualification,
      joinDate: DateTime.tryParse(joiningDate ?? ''),
      address: address,
      salary: salary ?? 0,
    );
  }
}

extension ClassModelMapper on ClassModel {
  SchoolClass toPortalClass({int studentCount = 0}) {
    return SchoolClass(
      id: id?.toString() ?? '',
      name: className,
      section: section ?? '',
      teacherName: classTeacher,
      totalStudents: studentCount,
    );
  }
}

extension SubjectModelMapper on SubjectModel {
  Subject toPortalSubject() {
    return Subject(
      id: id?.toString() ?? subjectCode ?? '',
      name: subjectName,
      code: subjectCode ?? '',
      teacherId: teacherId?.toString(),
      classes: classId != null ? [classId.toString()] : const [],
    );
  }
}

extension SettingsModelMapper on SettingsModel {
  SchoolSettings toPortalSettings() {
    return SchoolSettings(
      id: id?.toString() ?? '1',
      schoolName: schoolName ?? 'School',
      schoolAddress: schoolAddress ?? '',
      schoolEmail: schoolEmail ?? '',
      schoolPhone: schoolPhone ?? '',
      schoolWebsite: schoolWebsite ?? '',
      principalName: principalName ?? '',
      schoolMotto: schoolMotto ?? '',
      registrationNo: registrationNo ?? '',
      academicSession: academicSession ?? '',
      examPassPercentage: examPassPercentage ?? 40,
      logoPath: logoPath,
      stampPath: stampPath,
    );
  }
}

extension PortalSettingsMapper on SchoolSettings {
  SettingsModel toSettingsModel({int? existingId}) {
    return SettingsModel(
      id: existingId ?? int.tryParse(id),
      schoolName: schoolName,
      schoolAddress: schoolAddress,
      schoolPhone: schoolPhone,
      schoolEmail: schoolEmail,
      schoolWebsite: schoolWebsite,
      principalName: principalName,
      schoolMotto: schoolMotto,
      registrationNo: registrationNo,
      academicSession: academicSession,
      logoPath: logoPath,
      stampPath: stampPath,
      examPassPercentage: examPassPercentage,
    );
  }
}

String mapDbRoleToUi(String role) {
  switch (role.toLowerCase()) {
    case 'super_admin':
    case 'admin':
      return 'Admin';
    case 'teacher':
      return 'Teacher';
    case 'student':
      return 'Student';
    case 'parent':
      return 'Parent';
    default:
      if (role.isEmpty) return 'Admin';
      return role[0].toUpperCase() + role.substring(1);
  }
}
