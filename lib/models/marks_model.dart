import 'dart:convert';

class MarksModel {
  final int? id;
  final int studentId;
  final int examId;
  final int subjectId;
  final double obtainedMarks;
  final double totalMarks;
  final String? grade;
  final String? remarks;

  MarksModel({
    this.id,
    required this.studentId,
    required this.examId,
    required this.subjectId,
    required this.obtainedMarks,
    required this.totalMarks,
    this.grade,
    this.remarks,
  });

  MarksModel copyWith({
    int? id,
    int? studentId,
    int? examId,
    int? subjectId,
    double? obtainedMarks,
    double? totalMarks,
    String? grade,
    String? remarks,
  }) {
    return MarksModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      examId: examId ?? this.examId,
      subjectId: subjectId ?? this.subjectId,
      obtainedMarks: obtainedMarks ?? this.obtainedMarks,
      totalMarks: totalMarks ?? this.totalMarks,
      grade: grade ?? this.grade,
      remarks: remarks ?? this.remarks,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'exam_id': examId,
      'subject_id': subjectId,
      'obtained_marks': obtainedMarks,
      'total_marks': totalMarks,
      'grade': grade,
      'remarks': remarks,
    };
  }

  factory MarksModel.fromMap(Map<String, dynamic> map) {
    return MarksModel(
      id: map['id'],
      studentId: map['student_id'] ?? 0,
      examId: map['exam_id'] ?? 0,
      subjectId: map['subject_id'] ?? 0,
      obtainedMarks: map['obtained_marks']?.toDouble() ?? 0.0,
      totalMarks: map['total_marks']?.toDouble() ?? 0.0,
      grade: map['grade'],
      remarks: map['remarks'],
    );
  }

  String toJson() => json.encode(toMap());

  factory MarksModel.fromJson(String source) => MarksModel.fromMap(json.decode(source));
}
