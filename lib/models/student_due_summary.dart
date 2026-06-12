class StudentDueSummary {
  final int studentId;
  final String studentName;
  final String? classLabel;
  final String? fatherName;
  final double totalDue;
  final double monthFee;
  final double previousDues;
  final int overdueFeeCount;
  final String? oldestDueDate;

  StudentDueSummary({
    required this.studentId,
    required this.studentName,
    this.classLabel,
    this.fatherName,
    required this.totalDue,
    this.monthFee = 0,
    this.previousDues = 0,
    this.overdueFeeCount = 0,
    this.oldestDueDate,
  });

  bool get isCriticallyOverdue => overdueFeeCount > 0;
}

class StudentFinancialSummary {
  final int studentId;
  final String studentName;
  final String? classLabel;
  final String? fatherName;
  final double totalDue;
  final double monthFee;
  final double previousDues;
  final double monthFeeGross;
  final double previousDuesGross;
  final double totalPaid;
  final List<PendingFeeLine> pendingFees;

  StudentFinancialSummary({
    required this.studentId,
    required this.studentName,
    this.classLabel,
    this.fatherName,
    required this.totalDue,
    this.monthFee = 0,
    this.previousDues = 0,
    this.monthFeeGross = 0,
    this.previousDuesGross = 0,
    this.totalPaid = 0,
    this.pendingFees = const [],
  });

  /// Full fee amounts for pending fees (before payments).
  double get totalGross => monthFeeGross + previousDuesGross;

  /// Amount already paid toward pending fees.
  double get pendingPaid =>
      pendingFees.fold(0.0, (sum, line) => sum + line.paidAmount);
}

class PendingFeeLine {
  final int feeId;
  final String? feeType;
  final double amount;
  final double paidAmount;
  final double balance;
  final String? dueDate;

  PendingFeeLine({
    required this.feeId,
    this.feeType,
    required this.amount,
    this.paidAmount = 0,
    required this.balance,
    this.dueDate,
  });
}
