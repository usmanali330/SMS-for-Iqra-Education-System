import 'dart:convert';

class ExamModel {
  final int? id;
  final String examName;
  final String? examType;
  final int? classId;
  final String? startDate;
  final String? endDate;
  final int? totalMarks;
  final int? passingMarks;

  ExamModel({
    this.id,
    required this.examName,
    this.examType,
    this.classId,
    this.startDate,
    this.endDate,
    this.totalMarks,
    this.passingMarks,
  });

  ExamModel copyWith({
    int? id,
    String? examName,
    String? examType,
    int? classId,
    String? startDate,
    String? endDate,
    int? totalMarks,
    int? passingMarks,
  }) {
    return ExamModel(
      id: id ?? this.id,
      examName: examName ?? this.examName,
      examType: examType ?? this.examType,
      classId: classId ?? this.classId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalMarks: totalMarks ?? this.totalMarks,
      passingMarks: passingMarks ?? this.passingMarks,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exam_name': examName,
      'exam_type': examType,
      'class_id': classId,
      'start_date': startDate,
      'end_date': endDate,
      'total_marks': totalMarks,
      'passing_marks': passingMarks,
    };
  }

  factory ExamModel.fromMap(Map<String, dynamic> map) {
    return ExamModel(
      id: map['id'],
      examName: map['exam_name'] ?? '',
      examType: map['exam_type'],
      classId: map['class_id'],
      startDate: map['start_date'],
      endDate: map['end_date'],
      totalMarks: map['total_marks'],
      passingMarks: map['passing_marks'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ExamModel.fromJson(String source) => ExamModel.fromMap(json.decode(source));
}
