class SalaryPayoutModel {
  final int? id;
  final int teacherId;
  final double amount;
  final String month;
  final String? paymentDate;
  final String status;
  final String? paymentMethod;
  final String? reference;
  final String? remarks;
  final String? createdAt;

  SalaryPayoutModel({
    this.id,
    required this.teacherId,
    required this.amount,
    required this.month,
    this.paymentDate,
    this.status = 'Paid',
    this.paymentMethod,
    this.reference,
    this.remarks,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'amount': amount,
      'month': month,
      'payment_date': paymentDate,
      'status': status,
      'payment_method': paymentMethod,
      'reference': reference,
      'remarks': remarks,
      'created_at': createdAt,
    };
  }

  factory SalaryPayoutModel.fromMap(Map<String, dynamic> map) {
    return SalaryPayoutModel(
      id: map['id'],
      teacherId: map['teacher_id'] ?? 0,
      amount: map['amount']?.toDouble() ?? 0.0,
      month: map['month'] ?? '',
      paymentDate: map['payment_date'],
      status: map['status'] ?? 'Paid',
      paymentMethod: map['payment_method'],
      reference: map['reference'],
      remarks: map['remarks'],
      createdAt: map['created_at'],
    );
  }
}
