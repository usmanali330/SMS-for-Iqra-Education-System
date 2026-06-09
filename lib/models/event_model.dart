import 'dart:convert';

class EventModel {
  final int? id;
  final String? title;
  final String? description;
  final String? eventDate;
  final String? eventType;

  EventModel({
    this.id,
    this.title,
    this.description,
    this.eventDate,
    this.eventType,
  });

  EventModel copyWith({
    int? id,
    String? title,
    String? description,
    String? eventDate,
    String? eventType,
  }) {
    return EventModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      eventDate: eventDate ?? this.eventDate,
      eventType: eventType ?? this.eventType,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'event_date': eventDate,
      'event_type': eventType,
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      eventDate: map['event_date'],
      eventType: map['event_type'],
    );
  }

  String toJson() => json.encode(toMap());

  factory EventModel.fromJson(String source) => EventModel.fromMap(json.decode(source));
}
