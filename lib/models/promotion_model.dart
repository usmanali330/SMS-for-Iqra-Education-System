import 'dart:convert';

class PromotionModel {
  final int? id;
  final int studentId;
  final String oldClass;
  final String newClass;
  final String promotedDate;
  final String promotedBy;

  PromotionModel({
    this.id,
    required this.studentId,
    required this.oldClass,
    required this.newClass,
    required this.promotedDate,
    required this.promotedBy,
  });

  PromotionModel copyWith({
    int? id,
    int? studentId,
    String? oldClass,
    String? newClass,
    String? promotedDate,
    String? promotedBy,
  }) {
    return PromotionModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      oldClass: oldClass ?? this.oldClass,
      newClass: newClass ?? this.newClass,
      promotedDate: promotedDate ?? this.promotedDate,
      promotedBy: promotedBy ?? this.promotedBy,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'old_class': oldClass,
      'new_class': newClass,
      'promoted_date': promotedDate,
      'promoted_by': promotedBy,
    };
  }

  factory PromotionModel.fromMap(Map<String, dynamic> map) {
    return PromotionModel(
      id: map['id'],
      studentId: map['student_id'] ?? 0,
      oldClass: map['old_class'] ?? '',
      newClass: map['new_class'] ?? '',
      promotedDate: map['promoted_date'] ?? '',
      promotedBy: map['promoted_by'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory PromotionModel.fromJson(String source) => PromotionModel.fromMap(json.decode(source));
}
