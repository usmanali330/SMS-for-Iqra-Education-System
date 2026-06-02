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
    return Card(
      elevation: 4,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colors.black12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSingleReceipt(context),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Divider(
                color: Colors.black26,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          "School's Fee Receipt",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const Text(
          "SCHOOL MANAGEMENT SYSTEM",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Colors.black87),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text("DATE", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            _buildLine(120),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildLabeledField("STUDENT NAME"),
            const SizedBox(width: 16),
            _buildLabeledField("CLASS"),
          ],
        ),
        const SizedBox(height: 16),
        Row(children: [_buildLabeledField("FATHER NAME")]),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildLabeledField("MONTH'S FEE"),
            const SizedBox(width: 16),
            _buildLabeledField("PREVIOUS DUES"),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildLabeledField("TOTAL DUES"),
            const SizedBox(width: 16),
            _buildLabeledField("RECEIVED"),
          ],
        ),
        const SizedBox(height: 16),
        Row(children: [_buildLabeledField("REMAINING DUES")]),
        const SizedBox(height: 24),
        Row(
          children: [
            _buildLabeledField("RECEIVED BY"),
            const SizedBox(width: 32),
            _buildLabeledField("SIGNATURE"),
          ],
        ),
      ],
    );
  }

  Widget _buildLabeledField(String label) {
    return Expanded(
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10,
              color: Colors.black,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: _buildLine(0)),
        ],
      ),
    );
  }

  Widget _buildLine(double width) {
    return Container(
      width: width > 0 ? width : null,
      height: 1,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.black, width: 1)),
      ),
    );
  }
}
