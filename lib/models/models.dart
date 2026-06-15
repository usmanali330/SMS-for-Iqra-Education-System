import 'dart:typed_data';
import 'settings_model.dart';

// User/Admin model
class User {
  final String id;
  final String name;
  final String email;
  final String role; // Admin, Teacher, Student, Parent
  final String? phone;
  final String? avatar;
  final String? username;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.avatar,
    this.username,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      username: json['username'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'phone': phone,
      'avatar': avatar,
      'username': username,
    };
  }
}

// Examination model
class Examination {
  final String id;
  final String name;
  final DateTime date;
  final int totalMarks;
  final int passMarks;

  Examination({
    required this.id,
    required this.name,
    required this.date,
    required this.totalMarks,
    required this.passMarks,
  });

  factory Examination.fromJson(Map<String, dynamic> json) {
    return Examination(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toString()),
      totalMarks: json['totalMarks'] ?? 0,
      passMarks: json['passMarks'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'totalMarks': totalMarks,
      'passMarks': passMarks,
    };
  }
}

// Notification model
class AppNotification {
  final String id;
  final String title;
  final String description;
  final String category;
  final String targetUsers;
  final String priority;
  final DateTime? expiryDate;
  final String createdBy;
  final DateTime createdDate;

  AppNotification({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.targetUsers,
    required this.priority,
    this.expiryDate,
    required this.createdBy,
    required this.createdDate,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      targetUsers: json['target_users'] ?? 'All',
      priority: json['priority'] ?? 'Low',
      expiryDate: json['expiry_date'] != null ? DateTime.parse(json['expiry_date']) : null,
      createdBy: json['created_by'] ?? '',
      createdDate: DateTime.parse(json['created_date'] ?? json['created_at'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'target_users': targetUsers,
      'priority': priority,
      'expiry_date': expiryDate?.toIso8601String(),
      'created_by': createdBy,
      'created_date': createdDate.toIso8601String(),
    };
  }
}

// Notification Read model
class NotificationRead {
  final String id;
  final String notificationId;
  final String userId;
  final DateTime readDate;

  NotificationRead({
    required this.id,
    required this.notificationId,
    required this.userId,
    required this.readDate,
  });

  factory NotificationRead.fromJson(Map<String, dynamic> json) {
    return NotificationRead(
      id: json['id']?.toString() ?? '',
      notificationId: json['notification_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      readDate: DateTime.parse(json['read_date'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'notification_id': notificationId,
      'user_id': userId,
      'read_date': readDate.toIso8601String(),
    };
  }
}

// Reminder model
class Reminder {
  final String id;
  final String title;
  final String description;
  final String reminderDate;
  final String reminderTime;
  final String reminderType;
  final String priority;
  final String assignedUser;
  final bool isCompleted;
  final DateTime createdAt;

  Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.reminderDate,
    required this.reminderTime,
    required this.reminderType,
    required this.priority,
    required this.assignedUser,
    required this.isCompleted,
    required this.createdAt,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      reminderDate: json['reminder_date'] ?? '',
      reminderTime: json['reminder_time'] ?? '',
      reminderType: json['reminder_type'] ?? '',
      priority: json['priority'] ?? 'Low',
      assignedUser: json['assigned_user'] ?? '',
      isCompleted: (json['is_completed'] == 1 || json['is_completed'] == true),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'reminder_date': reminderDate,
      'reminder_time': reminderTime,
      'reminder_type': reminderType,
      'priority': priority,
      'assigned_user': assignedUser,
      'is_completed': isCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

// Transport Route model
class TransportRoute {
  final String id;
  final String vehicleNo;
  final String routeName;
  final double fee;

  TransportRoute({
    required this.id,
    required this.vehicleNo,
    required this.routeName,
    required this.fee,
  });

  factory TransportRoute.fromJson(Map<String, dynamic> json) {
    return TransportRoute(
      id: json['id'] ?? '',
      vehicleNo: json['vehicleNo'] ?? '',
      routeName: json['routeName'] ?? '',
      fee: (json['fee'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleNo': vehicleNo,
      'routeName': routeName,
      'fee': fee,
    };
  }
}

// Library Book model
class LibraryBook {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final int quantity;
  final int availableQuantity;

  LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.quantity,
    required this.availableQuantity,
  });

  factory LibraryBook.fromJson(Map<String, dynamic> json) {
    return LibraryBook(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      isbn: json['isbn'] ?? '',
      quantity: json['quantity'] ?? 0,
      availableQuantity: json['availableQuantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'quantity': quantity,
      'availableQuantity': availableQuantity,
    };
  }
}

// Book Issue model
class BookIssue {
  final String id;
  final String bookId;
  final String studentName;
  final DateTime issueDate;
  final DateTime dueDate;

  BookIssue({
    required this.id,
    required this.bookId,
    required this.studentName,
    required this.issueDate,
    required this.dueDate,
  });

  factory BookIssue.fromJson(Map<String, dynamic> json) {
    return BookIssue(
      id: json['id'] ?? '',
      bookId: json['bookId'] ?? '',
      studentName: json['studentName'] ?? '',
      issueDate: DateTime.parse(json['issueDate'] ?? DateTime.now().toString()),
      dueDate: DateTime.parse(json['dueDate'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'studentName': studentName,
      'issueDate': issueDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
    };
  }
}

// Timetable model
class TimetableEntry {
  final String id;
  final String className;
  final String day;
  final String period;
  final String subject;
  final String teacher;
  final String? override;

  TimetableEntry({
    required this.id,
    required this.className,
    required this.day,
    required this.period,
    required this.subject,
    required this.teacher,
    this.override,
  });

  factory TimetableEntry.fromJson(Map<String, dynamic> json) {
    return TimetableEntry(
      id: json['id'] ?? '',
      className: json['className'] ?? '',
      day: json['day'] ?? '',
      period: json['period'] ?? '',
      subject: json['subject'] ?? '',
      teacher: json['teacher'] ?? '',
      override: json['override'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'className': className,
      'day': day,
      'period': period,
      'subject': subject,
      'teacher': teacher,
      'override': override,
    };
  }
}

// School Settings model
class SchoolSettings {
  final String id;
  final String schoolName;
  final String schoolAddress;
  final String schoolPhone;
  final String schoolEmail;
  final String schoolWebsite;
  final String principalName;
  final String schoolMotto;
  final String registrationNo;
  final String academicSession;
  final String? logoPath;
  final String? stampPath;
  final int examPassPercentage;
  final Uint8List? logoBytes;
  final Uint8List? stampBytes;

  SchoolSettings({
    required this.id,
    required this.schoolName,
    required this.schoolAddress,
    required this.schoolPhone,
    required this.schoolEmail,
    required this.schoolWebsite,
    required this.principalName,
    required this.schoolMotto,
    required this.registrationNo,
    required this.academicSession,
    this.logoPath,
    this.stampPath,
    required this.examPassPercentage,
    this.logoBytes,
    this.stampBytes,
  });

  factory SchoolSettings.fromJson(Map<String, dynamic> json) {
    return SchoolSettings(
      id: json['id']?.toString() ?? '',
      schoolName: json['school_name'] ?? '',
      schoolAddress: json['school_address'] ?? '',
      schoolPhone: json['school_phone'] ?? '',
      schoolEmail: json['school_email'] ?? '',
      schoolWebsite: json['school_website'] ?? '',
      principalName: json['principal_name'] ?? '',
      schoolMotto: json['school_motto'] ?? '',
      registrationNo: json['registration_no'] ?? '',
      academicSession: json['academic_session'] ?? '',
      logoPath: json['logo_path'],
      stampPath: json['stamp_path'],
      examPassPercentage: json['exam_pass_percentage'] ?? 40,
      logoBytes: json['logo_bytes'],
      stampBytes: json['stamp_bytes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_name': schoolName,
      'school_address': schoolAddress,
      'school_phone': schoolPhone,
      'school_email': schoolEmail,
      'school_website': schoolWebsite,
      'principal_name': principalName,
      'school_motto': schoolMotto,
      'registration_no': registrationNo,
      'academic_session': academicSession,
      'logo_path': logoPath,
      'stamp_path': stampPath,
      'exam_pass_percentage': examPassPercentage,
      'logo_bytes': logoBytes,
      'stamp_bytes': stampBytes,
    };
  }

  SchoolSettings copyWith({
    String? id,
    String? schoolName,
    String? schoolAddress,
    String? schoolPhone,
    String? schoolEmail,
    String? schoolWebsite,
    String? principalName,
    String? schoolMotto,
    String? registrationNo,
    String? academicSession,
    String? logoPath,
    String? stampPath,
    int? examPassPercentage,
    Uint8List? logoBytes,
    Uint8List? stampBytes,
  }) {
    return SchoolSettings(
      id: id ?? this.id,
      schoolName: schoolName ?? this.schoolName,
      schoolAddress: schoolAddress ?? this.schoolAddress,
      schoolPhone: schoolPhone ?? this.schoolPhone,
      schoolEmail: schoolEmail ?? this.schoolEmail,
      schoolWebsite: schoolWebsite ?? this.schoolWebsite,
      principalName: principalName ?? this.principalName,
      schoolMotto: schoolMotto ?? this.schoolMotto,
      registrationNo: registrationNo ?? this.registrationNo,
      academicSession: academicSession ?? this.academicSession,
      logoPath: logoPath ?? this.logoPath,
      stampPath: stampPath ?? this.stampPath,
      examPassPercentage: examPassPercentage ?? this.examPassPercentage,
      logoBytes: logoBytes ?? this.logoBytes,
      stampBytes: stampBytes ?? this.stampBytes,
    );
  }

  /// Convert to SettingsModel for repository operations
  SettingsModel toSettingsModel({int? existingId}) {
    return SettingsModel(
      id: existingId,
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

  /// Convert to portal settings (returns itself as SchoolSettings)
  SchoolSettings toPortalSettings() {
    return this;
  }
}

// Student Model
class Student {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String rollNumber;
  final String className;
  final String section;
  final int? classId;
  final int? sectionId;
  final String? parentName;
  final String? parentPhone;
  final String? parentEmail;
  final String? bloodGroup;
  final String? gender;
  final DateTime? dateOfBirth;
  final DateTime admissionDate;
  final String? address;
  final String? guardianName;
  final String? guardianContact;
  final String? guardianEmail;
  final String? emergencyContact;
  final double attendancePercentage;
  final double gpa;
  final String feeStatus; // Paid, Pending, Due

  Student({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.rollNumber,
    required this.className,
    required this.section,
    this.classId,
    this.sectionId,
    this.parentName,
    this.parentPhone,
    this.parentEmail,
    this.bloodGroup,
    this.gender,
    this.dateOfBirth,
    required this.admissionDate,
    this.address,
    this.guardianName,
    this.guardianContact,
    this.guardianEmail,
    this.emergencyContact,
    this.attendancePercentage = 0.0,
    this.gpa = 0.0,
    this.feeStatus = 'Pending',
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      rollNumber: json['rollNumber'] ?? '',
      className: json['className'] ?? '',
      section: json['section'] ?? '',
      classId: json['classId'],
      sectionId: json['sectionId'],
      parentName: json['parentName'],
      parentPhone: json['parentPhone'],
      parentEmail: json['parentEmail'],
      bloodGroup: json['bloodGroup'],
      gender: json['gender'],
      dateOfBirth: json['dateOfBirth'] != null ? DateTime.parse(json['dateOfBirth']) : null,
      admissionDate: json['admissionDate'] != null ? DateTime.parse(json['admissionDate']) : DateTime.now(),
      address: json['address'],
      guardianName: json['guardianName'],
      guardianContact: json['guardianContact'],
      guardianEmail: json['guardianEmail'],
      emergencyContact: json['emergencyContact'],
      attendancePercentage: (json['attendancePercentage'] ?? 0.0).toDouble(),
      gpa: (json['gpa'] ?? 0.0).toDouble(),
      feeStatus: json['feeStatus'] ?? 'Pending',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'rollNumber': rollNumber,
      'className': className,
      'section': section,
      'classId': classId,
      'sectionId': sectionId,
      'parentName': parentName,
      'parentPhone': parentPhone,
      'parentEmail': parentEmail,
      'bloodGroup': bloodGroup,
      'gender': gender,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'admissionDate': admissionDate.toIso8601String(),
      'address': address,
      'guardianName': guardianName,
      'guardianContact': guardianContact,
      'guardianEmail': guardianEmail,
      'emergencyContact': emergencyContact,
      'attendancePercentage': attendancePercentage,
      'gpa': gpa,
      'feeStatus': feeStatus,
    };
  }
}

// Teacher Model
class Teacher {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? subject;
  final String? qualification;
  final DateTime? joinDate;
  final String? address;
  final double salary;
  final List<String> assignedClasses;
  final List<String> assignedSubjects;

  Teacher({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.subject,
    this.qualification,
    this.joinDate,
    this.address,
    this.salary = 0.0,
    this.assignedClasses = const [],
    this.assignedSubjects = const [],
  });

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      subject: json['subject'],
      qualification: json['qualification'],
      joinDate: json['joinDate'] != null ? DateTime.parse(json['joinDate']) : null,
      address: json['address'],
      salary: (json['salary'] ?? 0.0).toDouble(),
      assignedClasses: List<String>.from(json['assignedClasses'] ?? []),
      assignedSubjects: List<String>.from(json['assignedSubjects'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'subject': subject,
      'qualification': qualification,
      'joinDate': joinDate?.toIso8601String(),
      'address': address,
      'salary': salary,
      'assignedClasses': assignedClasses,
      'assignedSubjects': assignedSubjects,
    };
  }
}

// Parent Model
class Parent {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? address;
  final String? occupation;
  final List<String> childrenIds;

  Parent({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.address,
    this.occupation,
    this.childrenIds = const [],
  });

  factory Parent.fromJson(Map<String, dynamic> json) {
    return Parent(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'],
      occupation: json['occupation'],
      childrenIds: List<String>.from(json['childrenIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'occupation': occupation,
      'childrenIds': childrenIds,
    };
  }
}

// Fee Model
class Fee {
  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String feeType; // Tuition, Transport, Library, Hostel, etc.
  final double amount;
  final double paidAmount;
  final double pendingAmount;
  final DateTime dueDate;
  final DateTime? paidDate;
  final String status; // Paid, Pending, Overdue
  final String? fineAmount;

  Fee({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.feeType,
    required this.amount,
    this.paidAmount = 0.0,
    this.pendingAmount = 0.0,
    required this.dueDate,
    this.paidDate,
    this.status = 'Pending',
    this.fineAmount,
  });

  factory Fee.fromJson(Map<String, dynamic> json) {
    return Fee(
      id: json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      className: json['className'] ?? '',
      feeType: json['feeType'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0.0).toDouble(),
      pendingAmount: (json['pendingAmount'] ?? 0.0).toDouble(),
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : DateTime.now(),
      paidDate: json['paidDate'] != null ? DateTime.parse(json['paidDate']) : null,
      status: json['status'] ?? 'Pending',
      fineAmount: json['fineAmount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'className': className,
      'feeType': feeType,
      'amount': amount,
      'paidAmount': paidAmount,
      'pendingAmount': pendingAmount,
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'status': status,
      'fineAmount': fineAmount,
    };
  }
}

// Attendance Record Model
class AttendanceRecord {
  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String section;
  final DateTime date;
  final String status; // Present, Absent, Late, Excused
  final String? subject;
  final String? remark;

  AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.section,
    required this.date,
    required this.status,
    this.subject,
    this.remark,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      className: json['className'] ?? '',
      section: json['section'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      status: json['status'] ?? 'Absent',
      subject: json['subject'],
      remark: json['remark'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'className': className,
      'section': section,
      'date': date.toIso8601String(),
      'status': status,
      'subject': subject,
      'remark': remark,
    };
  }
}

// Grade/Marks Model
class Grade {
  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String subject;
  final String examName;
  final double obtainedMarks;
  final double totalMarks;
  final double percentage;
  final String grade;
  final String remark; // Pass, Fail, Average, Excellent
  final DateTime examDate;

  Grade({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.subject,
    required this.examName,
    required this.obtainedMarks,
    required this.totalMarks,
    required this.percentage,
    required this.grade,
    required this.remark,
    required this.examDate,
  });

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      id: json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      className: json['className'] ?? '',
      subject: json['subject'] ?? '',
      examName: json['examName'] ?? '',
      obtainedMarks: (json['obtainedMarks'] ?? 0.0).toDouble(),
      totalMarks: (json['totalMarks'] ?? 0.0).toDouble(),
      percentage: (json['percentage'] ?? 0.0).toDouble(),
      grade: json['grade'] ?? '',
      remark: json['remark'] ?? '',
      examDate: json['examDate'] != null ? DateTime.parse(json['examDate']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'className': className,
      'subject': subject,
      'examName': examName,
      'obtainedMarks': obtainedMarks,
      'totalMarks': totalMarks,
      'percentage': percentage,
      'grade': grade,
      'remark': remark,
      'examDate': examDate.toIso8601String(),
    };
  }
}

// Class Model
class SchoolClass {
  final String id;
  final String name;
  final String section;
  final String? teacherId;
  final String? teacherName;
  final int totalStudents;
  final List<String> subjects;

  SchoolClass({
    required this.id,
    required this.name,
    required this.section,
    this.teacherId,
    this.teacherName,
    this.totalStudents = 0,
    this.subjects = const [],
  });

  factory SchoolClass.fromJson(Map<String, dynamic> json) {
    return SchoolClass(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      section: json['section'] ?? '',
      teacherId: json['teacherId'],
      teacherName: json['teacherName'],
      totalStudents: json['totalStudents'] ?? 0,
      subjects: List<String>.from(json['subjects'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'section': section,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'totalStudents': totalStudents,
      'subjects': subjects,
    };
  }
}

// Subject Model
class Subject {
  final String id;
  final String name;
  final String code;
  final String? teacherId;
  final String? teacherName;
  final List<String> classes;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    this.teacherId,
    this.teacherName,
    this.classes = const [],
  });

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      teacherId: json['teacherId'],
      teacherName: json['teacherName'],
      classes: List<String>.from(json['classes'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'teacherId': teacherId,
      'teacherName': teacherName,
      'classes': classes,
    };
  }
}

// Notice Model
class Notice {
  final String id;
  final String title;
  final String content;
  final String category; // Academic, Sports, Administrative, Event
  final DateTime date;
  final String postedBy;
  final String targetAudience; // All, Students, Teachers, Parents
  final bool isPinned;

  Notice({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.date,
    required this.postedBy,
    this.targetAudience = 'All',
    this.isPinned = false,
  });

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      category: json['category'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      postedBy: json['postedBy'] ?? '',
      targetAudience: json['targetAudience'] ?? 'All',
      isPinned: json['isPinned'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'category': category,
      'date': date.toIso8601String(),
      'postedBy': postedBy,
      'targetAudience': targetAudience,
      'isPinned': isPinned,
    };
  }
}

// Report Card Model
class ReportCard {
  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String section;
  final String examName;
  final DateTime examDate;
  final List<Grade> grades;
  final double totalObtained;
  final double totalMarks;
  final double percentage;
  final String overallGrade;
  final String rank;
  final String? remarks;

  ReportCard({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.section,
    required this.examName,
    required this.examDate,
    required this.grades,
    required this.totalObtained,
    required this.totalMarks,
    required this.percentage,
    required this.overallGrade,
    required this.rank,
    this.remarks,
  });

  factory ReportCard.fromJson(Map<String, dynamic> json) {
    return ReportCard(
      id: json['id'] ?? '',
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      className: json['className'] ?? '',
      section: json['section'] ?? '',
      examName: json['examName'] ?? '',
      examDate: json['examDate'] != null ? DateTime.parse(json['examDate']) : DateTime.now(),
      grades: (json['grades'] as List<dynamic>? ?? []).map((g) => Grade.fromJson(g)).toList(),
      totalObtained: (json['totalObtained'] ?? 0.0).toDouble(),
      totalMarks: (json['totalMarks'] ?? 0.0).toDouble(),
      percentage: (json['percentage'] ?? 0.0).toDouble(),
      overallGrade: json['overallGrade'] ?? '',
      rank: json['rank'] ?? '',
      remarks: json['remarks'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'className': className,
      'section': section,
      'examName': examName,
      'examDate': examDate.toIso8601String(),
      'grades': grades.map((g) => g.toJson()).toList(),
      'totalObtained': totalObtained,
      'totalMarks': totalMarks,
      'percentage': percentage,
      'overallGrade': overallGrade,
      'rank': rank,
      'remarks': remarks,
    };
  }
}
