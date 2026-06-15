import 'dart:convert';

class GradeModel {
  final int? id;
  final String gradeName;
  final double minPercentage;
  final double maxPercentage;
  final double gradePoint;
  final String? remarks;

  GradeModel({
    this.id,
    required this.gradeName,
    required this.minPercentage,
    required this.maxPercentage,
    required this.gradePoint,
    this.remarks,
  });

  GradeModel copyWith({
    int? id,
    String? gradeName,
    double? minPercentage,
    double? maxPercentage,
    double? gradePoint,
    String? remarks,
  }) {
    return GradeModel(
      id: id ?? this.id,
      gradeName: gradeName ?? this.gradeName,
      minPercentage: minPercentage ?? this.minPercentage,
      maxPercentage: maxPercentage ?? this.maxPercentage,
      gradePoint: gradePoint ?? this.gradePoint,
      remarks: remarks ?? this.remarks,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'grade_name': gradeName,
      'min_percentage': minPercentage,
      'max_percentage': maxPercentage,
      'grade_point': gradePoint,
      'remarks': remarks,
    };
  }

  factory GradeModel.fromMap(Map<String, dynamic> map) {
    return GradeModel(
      id: map['id'],
      gradeName: map['grade_name'] ?? '',
      minPercentage: (map['min_percentage'] ?? 0).toDouble(),
      maxPercentage: (map['max_percentage'] ?? 0).toDouble(),
      gradePoint: (map['grade_point'] ?? 0).toDouble(),
      remarks: map['remarks'],
    );
  }

  String toJson() => json.encode(toMap());

  factory GradeModel.fromJson(String source) => GradeModel.fromMap(json.decode(source));
}
