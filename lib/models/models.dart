// User/Admin model
class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? avatar;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      avatar: json['avatar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'avatar': avatar,
    };
  }
}

// Examination model
class Examination {
  final String id;
  final String name;
  final DateTime date;
  final int totalMarks;
  final int passMarks;

  Examination({
    required this.id,
    required this.name,
    required this.date,
    required this.totalMarks,
    required this.passMarks,
  });

  factory Examination.fromJson(Map<String, dynamic> json) {
    return Examination(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toString()),
      totalMarks: json['totalMarks'] ?? 0,
      passMarks: json['passMarks'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'totalMarks': totalMarks,
      'passMarks': passMarks,
    };
  }
}

// Notification model
class AppNotification {
  final String id;
  final String title;
  final String message;
  final String target;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.target,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      target: json['target'] ?? 'All',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'target': target,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

// Reminder model
class Reminder {
  final String id;
  final String title;
  final String message;
  final String target;
  final DateTime remindAt;
  final DateTime createdAt;

  Reminder({
    required this.id,
    required this.title,
    required this.message,
    required this.target,
    required this.remindAt,
    required this.createdAt,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      target: json['target'] ?? 'All',
      remindAt: DateTime.parse(json['remindAt'] ?? DateTime.now().toString()),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'target': target,
      'remindAt': remindAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

// Transport Route model
class TransportRoute {
  final String id;
  final String vehicleNo;
  final String routeName;
  final double fee;

  TransportRoute({
    required this.id,
    required this.vehicleNo,
    required this.routeName,
    required this.fee,
  });

  factory TransportRoute.fromJson(Map<String, dynamic> json) {
    return TransportRoute(
      id: json['id'] ?? '',
      vehicleNo: json['vehicleNo'] ?? '',
      routeName: json['routeName'] ?? '',
      fee: (json['fee'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehicleNo': vehicleNo,
      'routeName': routeName,
      'fee': fee,
    };
  }
}

// Library Book model
class LibraryBook {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final int quantity;
  final int availableQuantity;

  LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.quantity,
    required this.availableQuantity,
  });

  factory LibraryBook.fromJson(Map<String, dynamic> json) {
    return LibraryBook(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      isbn: json['isbn'] ?? '',
      quantity: json['quantity'] ?? 0,
      availableQuantity: json['availableQuantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'quantity': quantity,
      'availableQuantity': availableQuantity,
    };
  }
}

// Book Issue model
class BookIssue {
  final String id;
  final String bookId;
  final String studentName;
  final DateTime issueDate;
  final DateTime dueDate;

  BookIssue({
    required this.id,
    required this.bookId,
    required this.studentName,
    required this.issueDate,
    required this.dueDate,
  });

  factory BookIssue.fromJson(Map<String, dynamic> json) {
    return BookIssue(
      id: json['id'] ?? '',
      bookId: json['bookId'] ?? '',
      studentName: json['studentName'] ?? '',
      issueDate: DateTime.parse(json['issueDate'] ?? DateTime.now().toString()),
      dueDate: DateTime.parse(json['dueDate'] ?? DateTime.now().toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'studentName': studentName,
      'issueDate': issueDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
    };
  }
}

// Timetable model
class TimetableEntry {
  final String id;
  final String className;
  final String day;
  final String period;
  final String subject;
  final String teacher;
  final String? override;

  TimetableEntry({
    required this.id,
    required this.className,
    required this.day,
    required this.period,
    required this.subject,
    required this.teacher,
    this.override,
  });

  factory TimetableEntry.fromJson(Map<String, dynamic> json) {
    return TimetableEntry(
      id: json['id'] ?? '',
      className: json['className'] ?? '',
      day: json['day'] ?? '',
      period: json['period'] ?? '',
      subject: json['subject'] ?? '',
      teacher: json['teacher'] ?? '',
      override: json['override'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'className': className,
      'day': day,
      'period': period,
      'subject': subject,
      'teacher': teacher,
      'override': override,
    };
  }
}

// School Settings model
class SchoolSettings {
  final String id;
  final String schoolName;
  final String schoolAddress;
  final String schoolEmail;
  final String schoolPhone;
  final int examPassPercentage;
  final String? schoolLogoPath;

  SchoolSettings({
    required this.id,
    required this.schoolName,
    required this.schoolAddress,
    required this.schoolEmail,
    required this.schoolPhone,
    required this.examPassPercentage,
    this.schoolLogoPath,
  });

  factory SchoolSettings.fromJson(Map<String, dynamic> json) {
    return SchoolSettings(
      id: json['id'] ?? '',
      schoolName: json['schoolName'] ?? '',
      schoolAddress: json['schoolAddress'] ?? '',
      schoolEmail: json['schoolEmail'] ?? '',
      schoolPhone: json['schoolPhone'] ?? '',
      examPassPercentage: json['examPassPercentage'] ?? 40,
      schoolLogoPath: json['schoolLogoPath'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'schoolName': schoolName,
      'schoolAddress': schoolAddress,
      'schoolEmail': schoolEmail,
      'schoolPhone': schoolPhone,
      'examPassPercentage': examPassPercentage,
      'schoolLogoPath': schoolLogoPath,
    };
  }
}
