/// The fee workbook's formulas, free of database and UI code.
/// Months are `YYYY-MM` strings so they sort and compare as text.
library;

const _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String monthKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}';

DateTime monthStart(String month) => DateTime(
  int.parse(month.substring(0, 4)),
  int.parse(month.substring(5, 7)),
);

/// `Nov-2026`, or `Nov-26` when [short].
String monthLabel(String month, {bool short = false}) {
  final date = monthStart(month);
  final year = short ? date.year.toString().substring(2) : '${date.year}';
  return '${_monthNames[date.month - 1]}-$year';
}

/// `01-Nov-2026`; returns the input when it is not a date.
String dayLabel(String? isoDate) {
  final date = DateTime.tryParse(isoDate ?? '');
  if (date == null) return isoDate ?? '';
  return '${date.day.toString().padLeft(2, '0')}-'
      '${_monthNames[date.month - 1]}-${date.year}';
}

/// Sheet number format `#,##0`, with `-` for zero.
String rupees(int value) {
  if (value == 0) return '-';
  final digits = value.abs().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return value < 0 ? '-$digits' : digits;
}

int sessionYearOf(String month, int startMonth) {
  final date = monthStart(month);
  return date.month < startMonth ? date.year - 1 : date.year;
}

/// The twelve months of the session that begins in [year].
List<String> sessionMonths(int year, int startMonth) =>
    List.generate(12, (i) => monthKey(DateTime(year, startMonth + i)));

String sessionLabel(int year) =>
    '$year-${((year + 1) % 100).toString().padLeft(2, '0')}';

/// Charge columns of the Bills sheet, in sheet order.
class FeeHeads {
  final int monthly;
  final int admission;
  final int exam;
  final int transport;
  final int copies;
  final int others;
  final int discount;

  const FeeHeads({
    this.monthly = 0,
    this.admission = 0,
    this.exam = 0,
    this.transport = 0,
    this.copies = 0,
    this.others = 0,
    this.discount = 0,
  });

  int get total =>
      monthly + admission + exam + transport + copies + others - discount;

  FeeHeads operator +(FeeHeads other) => FeeHeads(
    monthly: monthly + other.monthly,
    admission: admission + other.admission,
    exam: exam + other.exam,
    transport: transport + other.transport,
    copies: copies + other.copies,
    others: others + other.others,
    discount: discount + other.discount,
  );
}

class BillEntry {
  final String month;
  final FeeHeads heads;
  final String? className;
  final String? billDate;

  const BillEntry({
    required this.month,
    required this.heads,
    this.className,
    this.billDate,
  });
}

class PaymentEntry {
  /// Month of the fee card on which the money was paid.
  final String month;
  final int amount;

  const PaymentEntry({required this.month, required this.amount});
}

class MonthRow {
  final String month;
  final FeeHeads heads;
  final int paid;

  /// Running balance at the end of this month.
  final int balance;

  const MonthRow({
    required this.month,
    required this.heads,
    required this.paid,
    required this.balance,
  });

  int get dues => heads.total;

  String get status {
    if (dues == 0 && paid == 0) return '-';
    if (paid >= dues) return 'Paid';
    return paid > 0 ? 'Partial' : 'Unpaid';
  }
}

class FeeCardFigures {
  final String month;
  final int sessionYear;
  final FeeHeads current;
  final int previousArrears;
  final int totalPaid;

  /// Twelve entries; months after the card month are null.
  final List<MonthRow?> rows;
  final List<String> months;

  const FeeCardFigures({
    required this.month,
    required this.sessionYear,
    required this.current,
    required this.previousArrears,
    required this.totalPaid,
    required this.rows,
    required this.months,
  });

  int get currentTotal => current.total;
  int get totalDues => currentTotal + previousArrears;
  int get remaining => totalDues - totalPaid;

  String get status {
    if (totalDues <= 0) return 'NO DUES';
    if (remaining <= 0) return 'PAID';
    return totalPaid > 0 ? 'PARTIALLY PAID' : 'UNPAID';
  }

  Iterable<MonthRow> get _filled => rows.whereType<MonthRow>();
  int get sessionDues => _filled.fold<int>(0, (sum, row) => sum + row.dues);
  int get sessionPaid => _filled.fold<int>(0, (sum, row) => sum + row.paid);
  int get sessionBalance => _filled.isEmpty ? 0 : _filled.last.balance;
}

class SessionSummary {
  final int year;
  final String? className;
  final int charged;
  final int paid;
  final int closingBalance;

  const SessionSummary({
    required this.year,
    required this.className,
    required this.charged,
    required this.paid,
    required this.closingBalance,
  });
}

/// One student's Bills and Payments rows plus Opening Balance.
class FeeAccount {
  final int openingBalance;
  final List<BillEntry> bills;
  final List<PaymentEntry> payments;

  const FeeAccount({
    this.openingBalance = 0,
    this.bills = const [],
    this.payments = const [],
  });

  int get totalBilled => bills.fold<int>(0, (sum, b) => sum + b.heads.total);
  int get totalPaid => payments.fold<int>(0, (sum, p) => sum + p.amount);
  int get balance => openingBalance + totalBilled - totalPaid;

  FeeHeads headsFor(String month) => bills
      .where((b) => b.month == month)
      .fold(const FeeHeads(), (sum, b) => sum + b.heads);

  int paidFor(String month) => payments
      .where((p) => p.month == month)
      .fold<int>(0, (sum, p) => sum + p.amount);

  /// Opening balance plus everything billed, less paid, before [month].
  int balanceBefore(String month) =>
      openingBalance +
      bills
          .where((b) => b.month.compareTo(month) < 0)
          .fold<int>(0, (sum, b) => sum + b.heads.total) -
      payments
          .where((p) => p.month.compareTo(month) < 0)
          .fold<int>(0, (sum, p) => sum + p.amount);

  /// What is still owed, applying all money paid to the oldest charge first.
  /// A null month is the Opening Balance.
  List<({String? month, int charged, int due})> unpaid() {
    var money = totalPaid + (openingBalance < 0 ? -openingBalance : 0);
    final charges = <(String?, int)>[
      if (openingBalance > 0) (null, openingBalance),
      for (final month in {for (final b in bills) b.month}.toList()..sort())
        (month, headsFor(month).total),
    ];
    final result = <({String? month, int charged, int due})>[];
    for (final (month, charged) in charges) {
      final applied = money.clamp(0, charged < 0 ? 0 : charged);
      money -= applied;
      if (charged > applied) {
        result.add((month: month, charged: charged, due: charged - applied));
      }
    }
    return result;
  }

  List<MonthRow> _monthRows(List<String> months) {
    var running = balanceBefore(months.first);
    return [
      for (final month in months)
        () {
          final heads = headsFor(month);
          final paid = paidFor(month);
          running += heads.total - paid;
          return MonthRow(
            month: month,
            heads: heads,
            paid: paid,
            balance: running,
          );
        }(),
    ];
  }

  FeeCardFigures card(String cardMonth, {int startMonth = 4}) {
    final year = sessionYearOf(cardMonth, startMonth);
    final months = sessionMonths(year, startMonth);
    final rows = _monthRows(months);
    return FeeCardFigures(
      month: cardMonth,
      sessionYear: year,
      current: headsFor(cardMonth),
      previousArrears: balanceBefore(cardMonth),
      totalPaid: paidFor(cardMonth),
      months: months,
      rows: [
        for (final row in rows) row.month.compareTo(cardMonth) > 0 ? null : row,
      ],
    );
  }

  /// The Student Statement month-wise block for one session.
  List<MonthRow> statement(int year, {int startMonth = 4}) =>
      _monthRows(sessionMonths(year, startMonth));

  /// The Student Statement lifetime block. Future sessions with no activity
  /// are left out.
  List<SessionSummary> lifetime({
    required int firstYear,
    required DateTime today,
    int startMonth = 4,
  }) {
    final lastActivity = [
      ...bills.map((b) => b.month),
      ...payments.map((p) => p.month),
      monthKey(today),
    ].reduce((a, b) => a.compareTo(b) > 0 ? a : b);
    final lastYear = sessionYearOf(lastActivity, startMonth);
    return [
      for (var year = firstYear; year <= lastYear; year++)
        () {
          final months = sessionMonths(year, startMonth).toSet();
          final billed = bills.where((b) => months.contains(b.month)).toList()
            ..sort((a, b) => a.month.compareTo(b.month));
          return SessionSummary(
            year: year,
            className: billed.isEmpty ? null : billed.last.className,
            charged: billed.fold<int>(0, (sum, b) => sum + b.heads.total),
            paid: payments
                .where((p) => months.contains(p.month))
                .fold<int>(0, (sum, p) => sum + p.amount),
            closingBalance: balanceBefore(
              monthKey(DateTime(year + 1, startMonth)),
            ),
          );
        }(),
    ];
  }
}
