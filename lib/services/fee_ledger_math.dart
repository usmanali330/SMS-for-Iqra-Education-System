class FeeAllocationTarget {
  final int voucherId;
  final String month;
  final int balanceMinor;

  const FeeAllocationTarget({
    required this.voucherId,
    required this.month,
    required this.balanceMinor,
  });
}

class FeeAllocation {
  final int voucherId;
  final int amountMinor;

  const FeeAllocation({required this.voucherId, required this.amountMinor});
}

class FeeAllocationPlan {
  final List<FeeAllocation> allocations;
  final int advanceMinor;

  const FeeAllocationPlan({
    required this.allocations,
    required this.advanceMinor,
  });
}

class FeeLedgerMath {
  const FeeLedgerMath._();

  static int netLineAmount({
    required int amountMinor,
    required int discountMinor,
  }) {
    if (amountMinor < 0) {
      throw ArgumentError.value(amountMinor, 'amountMinor', 'Cannot be negative');
    }
    if (discountMinor < 0 || discountMinor > amountMinor) {
      throw ArgumentError.value(
        discountMinor,
        'discountMinor',
        'Must be between zero and the line amount',
      );
    }
    return amountMinor - discountMinor;
  }

  static int remainingBalance({
    required int dueMinor,
    required int paidMinor,
  }) {
    if (dueMinor < 0 || paidMinor < 0) {
      throw ArgumentError('Due and paid amounts cannot be negative');
    }
    return (dueMinor - paidMinor).clamp(0, dueMinor).toInt();
  }

  static FeeAllocationPlan allocatePayment({
    required int paymentMinor,
    required String forMonth,
    required List<FeeAllocationTarget> outstanding,
  }) {
    if (paymentMinor <= 0) {
      throw ArgumentError.value(paymentMinor, 'paymentMinor', 'Must be positive');
    }
    if (!_isMonth(forMonth)) {
      throw ArgumentError.value(forMonth, 'forMonth', 'Expected YYYY-MM');
    }

    final targets = outstanding
        .where(
          (target) =>
              target.balanceMinor > 0 &&
              _isMonth(target.month) &&
              target.month.compareTo(forMonth) <= 0,
        )
        .toList()
      ..sort((a, b) {
        final aIsCurrent = a.month == forMonth;
        final bIsCurrent = b.month == forMonth;
        if (aIsCurrent != bIsCurrent) return aIsCurrent ? -1 : 1;
        final monthOrder = a.month.compareTo(b.month);
        return monthOrder != 0 ? monthOrder : a.voucherId.compareTo(b.voucherId);
      });

    var remaining = paymentMinor;
    final allocations = <FeeAllocation>[];
    for (final target in targets) {
      if (remaining == 0) break;
      final amount = remaining < target.balanceMinor
          ? remaining
          : target.balanceMinor;
      allocations.add(
        FeeAllocation(voucherId: target.voucherId, amountMinor: amount),
      );
      remaining -= amount;
    }
    return FeeAllocationPlan(
      allocations: List.unmodifiable(allocations),
      advanceMinor: remaining,
    );
  }

  static bool _isMonth(String value) {
    if (!RegExp(r'^\d{4}-\d{2}$').hasMatch(value)) return false;
    final month = int.tryParse(value.substring(5));
    return month != null && month >= 1 && month <= 12;
  }
}
