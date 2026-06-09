import 'dart:convert';

class SubjectModel {
  final int? id;
  final String? subjectCode;
  final String subjectName;
  final int? classId;
  final int? teacherId;
  final int? totalMarks;

  SubjectModel({
    this.id,
    this.subjectCode,
    required this.subjectName,
    this.classId,
    this.teacherId,
    this.totalMarks,
  });

  SubjectModel copyWith({
    int? id,
    String? subjectCode,
    String? subjectName,
    int? classId,
    int? teacherId,
    int? totalMarks,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      subjectCode: subjectCode ?? this.subjectCode,
      subjectName: subjectName ?? this.subjectName,
      classId: classId ?? this.classId,
      teacherId: teacherId ?? this.teacherId,
      totalMarks: totalMarks ?? this.totalMarks,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'subject_code': subjectCode,
      'subject_name': subjectName,
      'class_id': classId,
      'teacher_id': teacherId,
      'total_marks': totalMarks,
    };
  }

  factory SubjectModel.fromMap(Map<String, dynamic> map) {
    return SubjectModel(
      id: map['id'],
      subjectCode: map['subject_code'],
      subjectName: map['subject_name'] ?? '',
      classId: map['class_id'],
      teacherId: map['teacher_id'],
      totalMarks: map['total_marks'],
    );
  }

  String toJson() => json.encode(toMap());

  factory SubjectModel.fromJson(String source) => SubjectModel.fromMap(json.decode(source));
}
