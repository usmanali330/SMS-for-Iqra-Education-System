import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../utils/pdf_helper.dart';

class MonthlyFeeReceiptScreen extends StatelessWidget {
  const MonthlyFeeReceiptScreen({super.key});

  Future<void> _handlePrint(BuildContext context) async {
    final pdfData = await PdfHelper.generateFeeReceipt(
      studentName: "John Doe",
      className: "10th",
      fatherName: "Mr. Smith",
      month: "October 2023",
      monthFee: 2000.0,
      previousDues: 500.0,
      totalDues: 2500.0,
      received: 2500.0,
      remainingDues: 0.0,
      date: DateTimeHelper.formatDate(DateTime.now()),
    );
    await PdfHelper.printReceipt(pdfData);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ModuleHeader(
            title: 'Fee Receipt',
            subtitle: 'Generate and print student fee receipts',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildReceiptForm(context),
          const SizedBox(height: AppSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PrimaryButton(
                label: 'Print Receipt',
                onPressed: () => _handlePrint(context),
                width: 150,
              ),
              const SizedBox(width: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: () => _handlePrint(
                  context,
                ), // Reuse print logic for now as it shows preview
                icon: const Icon(Icons.download),
                label: const Text('Download PDF'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptForm(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Card(
      elevation: 4,
      color: isDark ? Theme.of(context).cardColor : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSingleReceipt(context),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Divider(
                color: Theme.of(context).dividerColor,
                thickness: 1,
                indent: 20,
                endIndent: 20,
              ),
            ),
            _buildSingleReceipt(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleReceipt(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black87;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "School's Fee Receipt",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        Text(
          "SCHOOL MANAGEMENT SYSTEM",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: secondaryTextColor),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text("DATE", style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(width: 8),
            _buildLine(context, 120),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildLabeledField(context, "STUDENT NAME"),
            const SizedBox(width: 16),
            _buildLabeledField(context, "CLASS"),
          ],
        ),
        const SizedBox(height: 16),
        Row(children: [_buildLabeledField(context, "FATHER NAME")]),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildLabeledField(context, "MONTH'S FEE"),
            const SizedBox(width: 16),
            _buildLabeledField(context, "PREVIOUS DUES"),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildLabeledField(context, "TOTAL DUES"),
            const SizedBox(width: 16),
            _buildLabeledField(context, "RECEIVED"),
          ],
        ),
        const SizedBox(height: 16),
        Row(children: [_buildLabeledField(context, "REMAINING DUES")]),
        const SizedBox(height: 24),
        Row(
          children: [
            _buildLabeledField(context, "RECEIVED BY"),
            const SizedBox(width: 32),
            _buildLabeledField(context, "SIGNATURE"),
          ],
        ),
      ],
    );
  }

  Widget _buildLabeledField(BuildContext context, String label) {
    final textColor = Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black;
    return Expanded(
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10,
              color: textColor,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: _buildLine(context, 0)),
        ],
      ),
    );
  }

  Widget _buildLine(BuildContext context, double width) {
    final lineColor = Theme.of(context).brightness == Brightness.dark ? Colors.white54 : Colors.black;
    return Container(
      width: width > 0 ? width : null,
      height: 1,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: lineColor, width: 1)),
      ),
    );
  }
}
