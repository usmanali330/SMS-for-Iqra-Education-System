import 'dart:convert';

class ResultModel {
  final int? id;
  final int studentId;
  final int examId;
  final double totalObtained;
  final double totalMarks;
  final double percentage;
  final String? grade;
  final double? gpa;
  final int? rank;
  final String? resultStatus;

  ResultModel({
    this.id,
    required this.studentId,
    required this.examId,
    required this.totalObtained,
    required this.totalMarks,
    required this.percentage,
    this.grade,
    this.gpa,
    this.rank,
    this.resultStatus,
  });

  ResultModel copyWith({
    int? id,
    int? studentId,
    int? examId,
    double? totalObtained,
    double? totalMarks,
    double? percentage,
    String? grade,
    double? gpa,
    int? rank,
    String? resultStatus,
  }) {
    return ResultModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      examId: examId ?? this.examId,
      totalObtained: totalObtained ?? this.totalObtained,
      totalMarks: totalMarks ?? this.totalMarks,
      percentage: percentage ?? this.percentage,
      grade: grade ?? this.grade,
      gpa: gpa ?? this.gpa,
      rank: rank ?? this.rank,
      resultStatus: resultStatus ?? this.resultStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'exam_id': examId,
      'total_obtained': totalObtained,
      'total_marks': totalMarks,
      'percentage': percentage,
      'grade': grade,
      'GPA': gpa,
      'rank': rank,
      'result_status': resultStatus,
    };
  }

  factory ResultModel.fromMap(Map<String, dynamic> map) {
    return ResultModel(
      id: map['id'],
      studentId: map['student_id'] ?? 0,
      examId: map['exam_id'] ?? 0,
      totalObtained: map['total_obtained']?.toDouble() ?? 0.0,
      totalMarks: map['total_marks']?.toDouble() ?? 0.0,
      percentage: map['percentage']?.toDouble() ?? 0.0,
      grade: map['grade'],
      gpa: map['GPA']?.toDouble(),
      rank: map['rank'],
      resultStatus: map['result_status'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ResultModel.fromJson(String source) => ResultModel.fromMap(json.decode(source));
}
