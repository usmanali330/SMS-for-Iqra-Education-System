import 'dart:convert';

class ResultModel {
  final int? id;
  final int studentId;
  final int examId;
  final int? classId;
  final int? sectionId;
  final double totalObtained;
  final double totalMarks;
  final double percentage;
  final String? grade;
  final double? gpa;
  final int? rank;
  final int? position;
  final String? resultStatus;
  final String? remarks;
  final String? updatedDate;

  ResultModel({
    this.id,
    required this.studentId,
    required this.examId,
    this.classId,
    this.sectionId,
    required this.totalObtained,
    required this.totalMarks,
    required this.percentage,
    this.grade,
    this.gpa,
    this.rank,
    this.position,
    this.resultStatus,
    this.remarks,
    this.updatedDate,
  });

  ResultModel copyWith({
    int? id,
    int? studentId,
    int? examId,
    int? classId,
    int? sectionId,
    double? totalObtained,
    double? totalMarks,
    double? percentage,
    String? grade,
    double? gpa,
    int? rank,
    int? position,
    String? resultStatus,
    String? remarks,
    String? updatedDate,
  }) {
    return ResultModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      examId: examId ?? this.examId,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      totalObtained: totalObtained ?? this.totalObtained,
      totalMarks: totalMarks ?? this.totalMarks,
      percentage: percentage ?? this.percentage,
      grade: grade ?? this.grade,
      gpa: gpa ?? this.gpa,
      rank: rank ?? this.rank,
      position: position ?? this.position,
      resultStatus: resultStatus ?? this.resultStatus,
      remarks: remarks ?? this.remarks,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'exam_id': examId,
      'class_id': classId,
      'section_id': sectionId,
      'total_obtained': totalObtained,
      'total_marks': totalMarks,
      'percentage': percentage,
      'grade': grade,
      'GPA': gpa,
      'rank': rank,
      'position': position,
      'result_status': resultStatus,
      'remarks': remarks,
      'updated_date': updatedDate,
    };
  }

  factory ResultModel.fromMap(Map<String, dynamic> map) {
    return ResultModel(
      id: map['id'],
      studentId: map['student_id'] ?? 0,
      examId: map['exam_id'] ?? 0,
      classId: map['class_id'],
      sectionId: map['section_id'],
      totalObtained: map['total_obtained']?.toDouble() ?? 0.0,
      totalMarks: map['total_marks']?.toDouble() ?? 0.0,
      percentage: map['percentage']?.toDouble() ?? 0.0,
      grade: map['grade'],
      gpa: map['GPA']?.toDouble(),
      rank: map['rank'],
      position: map['position'],
      resultStatus: map['result_status'],
      remarks: map['remarks'],
      updatedDate: map['updated_date'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ResultModel.fromJson(String source) => ResultModel.fromMap(json.decode(source));
}
