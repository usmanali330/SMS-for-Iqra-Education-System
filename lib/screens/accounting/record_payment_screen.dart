import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/accounting_provider.dart';
import '../../providers/fee_provider.dart';
import '../../providers/student_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class RecordPaymentScreen extends StatefulWidget {
  const RecordPaymentScreen({super.key});

  @override
  State<RecordPaymentScreen> createState() => _RecordPaymentScreenState();
}

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studentIdController = TextEditingController();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  final _remarksController = TextEditingController();

  String? _selectedPaymentMethod = 'Cash';
  final List<String> _paymentMethods = [
    'Cash',
    'Bank Transfer',
    'Cheque',
    'Online',
  ];

  @override
  void dispose() {
    _studentIdController.dispose();
    _amountController.dispose();
    _referenceController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _lookupStudent() async {
    final id = _studentIdController.text.trim();
    if (id.isEmpty) return;
    final student = await context.read<AccountingProvider>().lookupStudent(id);
    if (!mounted) return;
    if (student == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Student not found')),
      );
      return;
    }
    final finance = context.read<AccountingProvider>().selectedStudentFinance;
    if (finance != null && finance.totalDue > 0) {
      _amountController.text = finance.totalDue.toStringAsFixed(0);
    }
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;

    final accounting = context.read<AccountingProvider>();
    final amount = double.parse(_amountController.text);
    final result = await accounting.recordPaymentByIdentifier(
      identifier: _studentIdController.text.trim(),
      amount: amount,
      paymentMethod: _selectedPaymentMethod,
      reference: _referenceController.text.trim().isEmpty
          ? null
          : _referenceController.text.trim(),
      remarks: _remarksController.text.trim().isEmpty
          ? null
          : _remarksController.text.trim(),
    );

    if (!mounted) return;

    if (result.success) {
      await context.read<SchoolFeeProvider>().fetchSummary();
      await context.read<SchoolFeeProvider>().fetchAllFees(refresh: true);
      await context.read<StudentProvider>().fetchStudents(refresh: true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Payment recorded successfully')),
      );
      _amountController.clear();
      _referenceController.clear();
      _remarksController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? accounting.errorMessage ?? 'Failed'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounting = context.watch<AccountingProvider>();
    final finance = accounting.selectedStudentFinance;
    final student = accounting.lookedUpStudent;
    final studentProvider = context.watch<StudentProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Fee Collection',
              subtitle: 'Record new student fee payment',
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      children: [
                        AdaptiveFormGrid(
                          children: [
                            CustomTextField(
                              controller: _studentIdController,
                              label: 'Student ID / Admission No',
                              hint: 'e.g. STD001',
                              prefixIcon: Icons.search,
                              required: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter student ID';
                                }
                                return null;
                              },
                            ),
                            PrimaryButton(
                              label: 'Look Up',
                              icon: Icons.search,
                              isLoading: accounting.isLoading,
                              onPressed: _lookupStudent,
                            ),
                          ],
                        ),
                        if (student != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          _buildStudentSummary(studentProvider, student, finance),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        AdaptiveFormGrid(
                          children: [
                            CustomTextField(
                              controller: _amountController,
                              label: 'Amount Received',
                              hint: '0.00',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                              required: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter amount';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Please enter a valid number';
                                }
                                return null;
                              },
                            ),
                            CustomDropdown<String>(
                              label: 'Payment Method',
                              value: _selectedPaymentMethod,
                              items: _paymentMethods,
                              itemLabelBuilder: (val) => val,
                              onChanged: (val) =>
                                  setState(() => _selectedPaymentMethod = val),
                            ),
                          ],
                        ),
                        AdaptiveFormGrid(
                          children: [
                            CustomTextField(
                              controller: _referenceController,
                              label: 'Transaction ID / Reference',
                              hint: 'Enter reference number',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        CustomTextField(
                          controller: _remarksController,
                          label: 'Remarks',
                          hint: 'Additional notes',
                          maxLines: 3,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        _buildFormActions(accounting.isLoading),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentSummary(
    StudentProvider studentProvider,
    student,
    finance,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            studentProvider.fullName(student),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text('Class: ${studentProvider.classLabel(student)}'),
          if (finance != null) ...[
            const SizedBox(height: 8),
            Text('Outstanding balance: ₹${finance.totalDue.toStringAsFixed(0)}'),
            if (finance.pendingFees.isNotEmpty)
              Text(
                'Oldest due: ${finance.pendingFees.first.dueDate ?? '-'}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormActions(bool isLoading) {
    if (ResponsiveSize.isMobile(context)) {
      return Column(
        children: [
          PrimaryButton(
            label: 'Record Payment',
            isLoading: isLoading,
            onPressed: _submitPayment,
            width: double.infinity,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: AppSpacing.md),
        PrimaryButton(
          label: 'Record Payment',
          isLoading: isLoading,
          onPressed: _submitPayment,
          width: 200,
        ),
      ],
    );
  }
}
