import 'package:flutter_test/flutter_test.dart';
import 'package:school_management_system/services/fee_ledger_math.dart';

void main() {
  group('FeeLedgerMath', () {
    test('counts a fine as due and applies a discount to the line', () {
      final charge = FeeLedgerMath.netLineAmount(
        amountMinor: 100000,
        discountMinor: 10000,
      );
      final fine = FeeLedgerMath.netLineAmount(
        amountMinor: 2500,
        discountMinor: 0,
      );

      expect(charge + fine, 92500);
    });

    test('rejects a discount greater than its charge', () {
      expect(
        () => FeeLedgerMath.netLineAmount(
          amountMinor: 1000,
          discountMinor: 1001,
        ),
        throwsArgumentError,
      );
    });

    test('pays the selected month before older arrears', () {
      final plan = FeeLedgerMath.allocatePayment(
        paymentMinor: 270000,
        forMonth: '2026-05',
        outstanding: const [
          FeeAllocationTarget(
            voucherId: 1,
            month: '2026-04',
            balanceMinor: 300000,
          ),
          FeeAllocationTarget(
            voucherId: 2,
            month: '2026-05',
            balanceMinor: 170000,
          ),
        ],
      );

      expect(
        plan.allocations.map((allocation) => allocation.voucherId),
        [2, 1],
      );
      expect(plan.allocations.map((allocation) => allocation.amountMinor), [
        170000,
        100000,
      ]);
      expect(plan.advanceMinor, 0);
    });

    test('supports partial payments and retains excess as advance credit', () {
      final partial = FeeLedgerMath.allocatePayment(
        paymentMinor: 50000,
        forMonth: '2026-05',
        outstanding: const [
          FeeAllocationTarget(
            voucherId: 1,
            month: '2026-05',
            balanceMinor: 170000,
          ),
        ],
      );
      final excess = FeeLedgerMath.allocatePayment(
        paymentMinor: 500000,
        forMonth: '2026-05',
        outstanding: const [
          FeeAllocationTarget(
            voucherId: 1,
            month: '2026-04',
            balanceMinor: 300000,
          ),
          FeeAllocationTarget(
            voucherId: 2,
            month: '2026-05',
            balanceMinor: 170000,
          ),
        ],
      );

      expect(partial.allocations.single.amountMinor, 50000);
      expect(
        FeeLedgerMath.remainingBalance(
          dueMinor: 170000,
          paidMinor: 50000,
        ),
        120000,
      );
      expect(excess.advanceMinor, 30000);
    });
  });
}
