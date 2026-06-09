import 'dart:convert';

class NoticeModel {
  final int? id;
  final String? title;
  final String? description;
  final String? category;
  final String? createdBy;
  final String? createdDate;

  NoticeModel({
    this.id,
    this.title,
    this.description,
    this.category,
    this.createdBy,
    this.createdDate,
  });

  NoticeModel copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? createdBy,
    String? createdDate,
  }) {
    return NoticeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdBy: createdBy ?? this.createdBy,
      createdDate: createdDate ?? this.createdDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'created_by': createdBy,
      'created_date': createdDate,
    };
  }

  factory NoticeModel.fromMap(Map<String, dynamic> map) {
    return NoticeModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],
      createdBy: map['created_by'],
      createdDate: map['created_date'],
    );
  }

  String toJson() => json.encode(toMap());

  factory NoticeModel.fromJson(String source) => NoticeModel.fromMap(json.decode(source));
}
