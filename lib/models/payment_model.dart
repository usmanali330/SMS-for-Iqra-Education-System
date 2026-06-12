class PaymentModel {
  final int? id;
  final int? feeId;
  final int studentId;
  final double amount;
  final String? paymentMethod;
  final String? reference;
  final String? remarks;
  final String? receivedBy;
  final String? paymentDate;
  final String? createdAt;

  PaymentModel({
    this.id,
    this.feeId,
    required this.studentId,
    required this.amount,
    this.paymentMethod,
    this.reference,
    this.remarks,
    this.receivedBy,
    this.paymentDate,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fee_id': feeId,
      'student_id': studentId,
      'amount': amount,
      'payment_method': paymentMethod,
      'reference': reference,
      'remarks': remarks,
      'received_by': receivedBy,
      'payment_date': paymentDate,
      'created_at': createdAt,
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'],
      feeId: map['fee_id'],
      studentId: map['student_id'] ?? 0,
      amount: map['amount']?.toDouble() ?? 0.0,
      paymentMethod: map['payment_method'],
      reference: map['reference'],
      remarks: map['remarks'],
      receivedBy: map['received_by'],
      paymentDate: map['payment_date'],
      createdAt: map['created_at'],
    );
  }
}
