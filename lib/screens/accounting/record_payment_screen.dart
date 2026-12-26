import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/accounting_provider.dart';
import '../../providers/fee_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/providers.dart' hide NoticeProvider, TimetableProvider;
import '../../utils/pdf_helper.dart';
import '../../services/pdf_output_service.dart';
import '../../services/fee_service.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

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
  final _studentLookupFocusNode = FocusNode();
  bool _isLookingUp = false;
  String? _lookupMessage;
  bool _lookupMessageIsError = false;

  String? _selectedPaymentMethod = 'Cash';
  final List<String> _paymentMethods = [
    'Cash',
    'Bank Transfer',
    'Cheque',
    'Online',
  ];

  @override
  void dispose() {
    _studentLookupFocusNode.dispose();
    _studentIdController.dispose();
    _amountController.dispose();
    _referenceController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _lookupStudent() async {
    if (_isLookingUp) return;
    final id = _studentIdController.text.trim();
    if (id.isEmpty) {
      setState(() {
        _lookupMessage = 'Enter a student ID or admission number to look up.';
        _lookupMessageIsError = true;
      });
      _studentLookupFocusNode.requestFocus();
      return;
    }
    final accountingProvider = context.read<AccountingProvider>();
    _studentLookupFocusNode.unfocus();
    setState(() {
      _isLookingUp = true;
      _lookupMessage = null;
      _lookupMessageIsError = false;
    });
    try {
      final student = await accountingProvider.lookupStudent(id);
      if (!mounted) return;
      if (student == null) {
        setState(() {
          _lookupMessage =
              'No student found for "$id". Check the ID and try again.';
          _lookupMessageIsError = true;
        });
        return;
      }
      final finance = accountingProvider.selectedStudentFinance;
      if (finance != null && finance.totalDue > 0) {
        _amountController.text = finance.totalDue.toStringAsFixed(0);
      }
      setState(() {
        _lookupMessage = 'Student found. You can now record a payment.';
        _lookupMessageIsError = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _lookupMessage = 'Could not complete the lookup. Please try again.';
        _lookupMessageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _isLookingUp = false);
    }
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;

    final accounting = context.read<AccountingProvider>();
    final feeProvider = context.read<SchoolFeeProvider>();
    final studentProvider = context.read<StudentProvider>();
    final amount = double.parse(_amountController.text);
    final previousFinance = accounting.selectedStudentFinance;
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
      await feeProvider.fetchSummary();
      await feeProvider.fetchAllFees(refresh: true);
      await studentProvider.fetchStudents(refresh: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Payment recorded successfully'),
        ),
      );
      final student = accounting.lookedUpStudent;
      if (student != null) {
        final settings = context.read<SchoolSettingsProvider>();
        final studentStatus = student.id == null
            ? null
            : (await FeeService().studentStatuses([student.id!]))[student.id];
        final remaining =
            accounting.selectedStudentFinance?.totalDue ??
            (previousFinance?.totalDue ?? amount) - amount;
        final now = DateTime.now();
        final receipt = await PdfHelper.generateFeeReceipt(
          receiptNumber: 'RCPT-${now.millisecondsSinceEpoch}',
          studentName: studentProvider.fullName(student),
          className: studentProvider.classLabel(student),
          fatherName: student.fatherName ?? '-',
          studentId: student.studentId,
          admissionNo: student.admissionNo,
          rollNo: student.rollNo,
          month: DateFormat('MMMM yyyy').format(now),
          feeType: 'Fee Collection',
          monthFee: previousFinance?.totalDue ?? amount,
          previousDues: 0,
          totalDues: previousFinance?.totalDue ?? amount,
          received: amount,
          remainingDues: remaining < 0 ? 0 : remaining,
          dueDate: null,
          paymentDate: DateFormat('yyyy-MM-dd').format(now),
          paymentStatus: studentStatus ?? 'Pending',
          paymentMethod: _selectedPaymentMethod,
          date: DateFormat('dd MMM yyyy').format(now),
          receivedBy: 'Admin',
          schoolName: settings.documentSchoolName,
          schoolAddress: settings.schoolAddress,
          schoolPhone: settings.schoolPhone,
          logoBytes: settings.schoolLogoBytes,
        );
        await PdfOutputService.previewThenDownload(
          receipt,
          'Fee_Receipt_${student.admissionNo ?? student.id}.pdf',
        );
      }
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

    return Scaffold(
      appBar: const CustomAppBar(title: 'Record Payment'),
      body: SingleChildScrollView(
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
                          _buildLookupSection(),
                          if (student != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            _buildStudentSummary(
                              studentProvider,
                              student,
                              finance,
                            ),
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
                                onChanged: (val) => setState(
                                  () => _selectedPaymentMethod = val,
                                ),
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
      ),
    );
  }

  Widget _buildLookupSection() {
    const buttonHeight = 52.0;
    final searchField = CustomTextField(
      controller: _studentIdController,
      focusNode: _studentLookupFocusNode,
      label: 'Student ID / Admission No',
      hint: 'e.g. STD001',
      prefixIcon: Icons.search,
      required: true,
      onSubmitted: (_) => _lookupStudent(),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter student ID';
        }
        return null;
      },
    );
    final lookupButton = PrimaryButton(
      label: 'Lookup',
      icon: Icons.search,
      isLoading: _isLookingUp,
      onPressed: _isLookingUp ? null : _lookupStudent,
      width: 118,
      height: buttonHeight,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 560) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  searchField,
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Lookup',
                    icon: Icons.search,
                    isLoading: _isLookingUp,
                    onPressed: _isLookingUp ? null : _lookupStudent,
                    height: buttonHeight,
                  ),
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: searchField),
                const SizedBox(width: AppSpacing.md),
                lookupButton,
              ],
            );
          },
        ),
        if (_isLookingUp || _lookupMessage != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildLookupMessage(),
        ],
      ],
    );
  }

  Widget _buildLookupMessage() {
    final color = _isLookingUp
        ? AppTheme.textSecondary
        : _lookupMessageIsError
        ? AppTheme.errorRed
        : AppTokens.success;
    return Row(
      children: [
        if (_isLookingUp)
          const SizedBox(
            width: AppTokens.space16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        else
          Icon(
            _lookupMessageIsError
                ? Icons.error_outline
                : Icons.check_circle_outline,
            size: 18,
            color: color,
          ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            _isLookingUp ? 'Looking up student...' : _lookupMessage ?? '',
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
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
        borderRadius: BorderRadius.circular(AppTokens.radius10),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            studentProvider.fullName(student),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: AppTokens.font15,
            ),
          ),
          Text('Class: ${studentProvider.classLabel(student)}'),
          if (finance != null) ...[
            const SizedBox(height: AppTokens.space8),
            Text(
              'Outstanding balance: ${context.read<SchoolSettingsProvider>().formatCurrency(finance.totalDue)}',
            ),
            if (finance.pendingFees.isNotEmpty)
              Text(
                'Oldest due: ${finance.pendingFees.first.dueDate ?? '-'}',
                style: TextStyle(
                  color: AppTokens.mutedText,
                  fontSize: AppTokens.font12,
                ),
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
