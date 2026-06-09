import 'dart:convert';

class FeeModel {
  final int? id;
  final int studentId;
  final String? feeType;
  final double amount;
  final String? dueDate;
  final String? paymentDate;
  final String? paymentStatus;

  FeeModel({
    this.id,
    required this.studentId,
    this.feeType,
    required this.amount,
    this.dueDate,
    this.paymentDate,
    this.paymentStatus,
  });

  FeeModel copyWith({
    int? id,
    int? studentId,
    String? feeType,
    double? amount,
    String? dueDate,
    String? paymentDate,
    String? paymentStatus,
  }) {
    return FeeModel(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      feeType: feeType ?? this.feeType,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'student_id': studentId,
      'fee_type': feeType,
      'amount': amount,
      'due_date': dueDate,
      'payment_date': paymentDate,
      'payment_status': paymentStatus,
    };
  }

  factory FeeModel.fromMap(Map<String, dynamic> map) {
    return FeeModel(
      id: map['id'],
      studentId: map['student_id'] ?? 0,
      feeType: map['fee_type'],
      amount: map['amount']?.toDouble() ?? 0.0,
      dueDate: map['due_date'],
      paymentDate: map['payment_date'],
      paymentStatus: map['payment_status'],
    );
  }

  String toJson() => json.encode(toMap());

  factory FeeModel.fromJson(String source) => FeeModel.fromMap(json.decode(source));
}
