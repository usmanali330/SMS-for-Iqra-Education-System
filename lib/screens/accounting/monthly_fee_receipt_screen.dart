import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/accounting_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/providers.dart' show SchoolSettingsProvider;
import '../../themes/app_theme.dart';
import '../../utils/pdf_helper.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class MonthlyFeeReceiptScreen extends StatefulWidget {
  const MonthlyFeeReceiptScreen({super.key});

  @override
  State<MonthlyFeeReceiptScreen> createState() => _MonthlyFeeReceiptScreenState();
}

class _MonthlyFeeReceiptScreenState extends State<MonthlyFeeReceiptScreen> {
  final _studentIdController = TextEditingController();
  final _receivedController = TextEditingController();
  final _receivedByController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().fetchStudents();
    });
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _receivedController.dispose();
    _receivedByController.dispose();
    super.dispose();
  }

  Future<void> _lookupStudent() async {
    final id = _studentIdController.text.trim();
    if (id.isEmpty) return;
    await context.read<AccountingProvider>().lookupStudent(id);
    final finance = context.read<AccountingProvider>().selectedStudentFinance;
    if (finance != null && mounted) {
      // Show amount already paid; remaining balance is computed from gross total.
      _receivedController.text = finance.pendingPaid > 0
          ? finance.pendingPaid.toStringAsFixed(0)
          : '';
    }
  }

  Future<void> _handlePrint() async {
    final accounting = context.read<AccountingProvider>();
    final finance = accounting.selectedStudentFinance;
    final student = accounting.lookedUpStudent;
    final studentProvider = context.read<StudentProvider>();
    final settingsProvider = context.read<SchoolSettingsProvider>();

    if (student == null || finance == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please look up a student first')),
      );
      return;
    }

    final totalGross = finance.totalGross;
    final received = double.tryParse(_receivedController.text) ?? finance.pendingPaid;
    final remaining = (totalGross - received).clamp(0, double.infinity);
    final now = DateTime.now();
    final monthLabel =
        '${_monthName(now.month)} ${now.year}';

    final pdfData = await PdfHelper.generateFeeReceipt(
      studentName: studentProvider.fullName(student),
      className: studentProvider.classLabel(student),
      fatherName: student.fatherName ?? '-',
      month: monthLabel,
      monthFee: finance.monthFeeGross,
      previousDues: finance.previousDuesGross,
      totalDues: totalGross,
      received: received,
      remainingDues: remaining.toDouble(),
      date: DateTimeHelper.formatDate(DateTime.now()),
      schoolName: settingsProvider.schoolName,
      logoBytes: settingsProvider.schoolLogoBytes,
    );
    await PdfHelper.printReceipt(pdfData);
  }

  String _monthName(int month) {
    const names = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return names[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final accounting = context.watch<AccountingProvider>();
    final finance = accounting.selectedStudentFinance;
    final student = accounting.lookedUpStudent;
    final studentProvider = context.watch<StudentProvider>();
    final settingsProvider = context.watch<SchoolSettingsProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ModuleHeader(
            title: 'Fee Receipt',
            subtitle: 'Generate and print student fee receipts',
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AdaptiveFormGrid(
                children: [
                  CustomTextField(
                    controller: _studentIdController,
                    label: 'Student ID / Admission No',
                    hint: 'Search student',
                    prefixIcon: Icons.search,
                  ),
                  PrimaryButton(
                    label: 'Search',
                    icon: Icons.search,
                    onPressed: _lookupStudent,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildReceiptPreview(context, student, studentProvider, finance, settingsProvider),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PrimaryButton(
                label: 'Print Receipt',
                onPressed: student != null ? () => _handlePrint() : () {},
                width: 150,
              ),
              const SizedBox(width: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: student != null ? _handlePrint : null,
                icon: const Icon(Icons.download),
                label: const Text('Download PDF'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptPreview(
    BuildContext context,
    student,
    StudentProvider studentProvider,
    finance,
    SchoolSettingsProvider settingsProvider,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black87;

    final studentName = student != null ? studentProvider.fullName(student) : '';
    final className = student != null ? studentProvider.classLabel(student) : '';
    final fatherName = student?.fatherName ?? '';
    final monthFee = finance?.monthFeeGross ?? 0;
    final previousDues = finance?.previousDuesGross ?? 0;
    final totalGross = finance?.totalGross ?? 0;

    return Card(
      elevation: 4,
      color: isDark ? theme.cardColor : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (settingsProvider.schoolLogoBytes != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Image.memory(settingsProvider.schoolLogoBytes!, height: 60),
                ),
              ),
            Text(
              settingsProvider.schoolName,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            Text(
              "School's Fee Receipt",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: secondaryTextColor),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('DATE', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                const SizedBox(width: 8),
                Text(DateTimeHelper.formatDate(DateTime.now())),
              ],
            ),
            const SizedBox(height: 16),
            _receiptRow(context, 'STUDENT NAME', studentName, 'CLASS', className),
            const SizedBox(height: 16),
            _receiptRow(context, 'FATHER NAME', fatherName, null, null),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              "MONTH'S FEE",
              monthFee > 0 ? '₹${monthFee.toStringAsFixed(0)}' : '',
              'PREVIOUS DUES',
              previousDues > 0 ? '₹${previousDues.toStringAsFixed(0)}' : '',
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'TOTAL DUES',
              totalGross > 0 ? '₹${totalGross.toStringAsFixed(0)}' : '',
              'RECEIVED',
              '',
              secondChild: SizedBox(
                width: 120,
                child: TextField(
                  controller: _receivedController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: '0',
                    border: UnderlineInputBorder(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'REMAINING DUES',
              totalGross > 0
                  ? '₹${(totalGross - (double.tryParse(_receivedController.text) ?? finance?.pendingPaid ?? 0)).clamp(0, double.infinity).toStringAsFixed(0)}'
                  : '',
              null,
              null,
            ),
            const SizedBox(height: 24),
            _receiptRow(
              context,
              'RECEIVED BY',
              '',
              'SIGNATURE',
              '',
              firstChild: TextField(
                controller: _receivedByController,
                decoration: const InputDecoration(
                  isDense: true,
                  border: UnderlineInputBorder(),
                ),
              ),
            ),
            if (student == null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  'Search for a student to populate receipt data from the Fees module.',
                  style: TextStyle(color: AppTheme.warning, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _receiptRow(
    BuildContext context,
    String label1,
    String value1,
    String? label2,
    String? value2, {
    Widget? firstChild,
    Widget? secondChild,
  }) {
    final textColor = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Text(label1, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: textColor)),
              const SizedBox(width: 8),
              Expanded(child: firstChild ?? Text(value1)),
            ],
          ),
        ),
        if (label2 != null) ...[
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              children: [
                Text(label2, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: textColor)),
                const SizedBox(width: 8),
                Expanded(child: secondChild ?? Text(value2 ?? '')),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
