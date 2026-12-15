import 'dart:convert';

class AttendanceModel {
  final int? id;
  final int studentId;
  final int classId;
  final String date;
  final String status;

  AttendanceModel({
    this.id,
    required this.studentId,
    required this.classId,
    required this.date,
    required this.status,
  });

  AttendanceModel copyWith({
    int? id,
    int? studentId,
    int? classId,
    String? date,
    String? status,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'class_id': classId,
      'date': date,
      'status': status,
    };
  }

  factory AttendanceModel.fromMap(Map<String, dynamic> map) {
    return AttendanceModel(
      id: map['id'],
      studentId: map['student_id'] ?? 0,
      classId: map['class_id'] ?? 0,
      date: map['date'] ?? '',
      status: map['status'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory AttendanceModel.fromJson(String source) => AttendanceModel.fromMap(json.decode(source));
}

class AttendanceDaySummary {
  final String date;
  final int presentCount;
  final int totalCount;

  const AttendanceDaySummary({
    required this.date,
    required this.presentCount,
    required this.totalCount,
  });

  double get attendanceRate =>
      totalCount == 0 ? 0 : presentCount / totalCount;
}
