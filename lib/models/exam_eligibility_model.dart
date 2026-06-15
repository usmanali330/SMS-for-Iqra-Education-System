import 'dart:convert';

class ExamEligibilityModel {
  final int? id;
  final int examId;
  final int studentId;
  final bool isEligible;
  final String? reason;

  ExamEligibilityModel({
    this.id,
    required this.examId,
    required this.studentId,
    this.isEligible = true,
    this.reason,
  });

  ExamEligibilityModel copyWith({
    int? id,
    int? examId,
    int? studentId,
    bool? isEligible,
    String? reason,
  }) {
    return ExamEligibilityModel(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      studentId: studentId ?? this.studentId,
      isEligible: isEligible ?? this.isEligible,
      reason: reason ?? this.reason,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exam_id': examId,
      'student_id': studentId,
      'is_eligible': isEligible ? 1 : 0,
      'reason': reason,
    };
  }

  factory ExamEligibilityModel.fromMap(Map<String, dynamic> map) {
    return ExamEligibilityModel(
      id: map['id'],
      examId: map['exam_id'] ?? 0,
      studentId: map['student_id'] ?? 0,
      isEligible: (map['is_eligible'] ?? 1) == 1,
      reason: map['reason'],
    );
  }

  String toJson() => json.encode(toMap());

  factory ExamEligibilityModel.fromJson(String source) => ExamEligibilityModel.fromMap(json.decode(source));
}
