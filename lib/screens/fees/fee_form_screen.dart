import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fee_model.dart';
import '../../providers/fee_provider.dart';
import '../../providers/student_provider.dart';
import '../../repositories/fee_repository.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class FeeFormScreen extends StatefulWidget {
  final int? feeId;
  final bool fromAdministrator;

  const FeeFormScreen({
    super.key,
    this.feeId,
    this.fromAdministrator = false,
  });
  bool get isEdit => feeId != null;

  @override
  State<FeeFormScreen> createState() => _FeeFormScreenState();
}

class _FeeFormScreenState extends State<FeeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String get _returnRoute => widget.fromAdministrator ? '/administrator' : '/fees';
  final _amountController = TextEditingController();
  final _discountController = TextEditingController(text: '0');
  final _feeTypes = ['Tuition Fee', 'Admission Fee', 'Examination Fee', 'Transport Fee', 'Library Fee', 'Other'];
  int? _studentId;
  String? _feeType;
  DateTime? _dueDate;
  bool _loading = false;
  bool _init = true;
  FeeModel? _existing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    final studentProvider = context.read<StudentProvider>();
    await studentProvider.loadStudentsForPicker();
    if (widget.isEdit) {
      final fee = await FeeRepository().getFeeById(widget.feeId!);
      if (fee != null && mounted) {
        _existing = fee;
        _studentId = fee.studentId;
        _feeType = fee.feeType;
        _amountController.text = fee.amount.toString();
        _discountController.text = fee.discountAmount.toStringAsFixed(2);
        if (fee.dueDate != null) _dueDate = DateTime.tryParse(fee.dueDate!);
      }
    } else {
      _feeType = _feeTypes.first;
      _dueDate = DateTime.now().add(const Duration(days: 10));
    }
    if (mounted) setState(() => _init = false);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _studentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a student')),
      );
      return;
    }
    setState(() => _loading = true);
    final provider = context.read<SchoolFeeProvider>();
    final fee = FeeModel(
      id: _existing?.id,
      studentId: _studentId!,
      feeType: _feeType,
      amount: double.parse(_amountController.text.trim()),
      discountAmount: double.tryParse(_discountController.text.trim()) ?? 0,
      dueDate: _dueDate?.toIso8601String().split('T').first,
      paymentDate: _existing?.paymentDate,
      paymentStatus: null,
      voucherMonth: _existing?.voucherMonth,
    );
    final success = await provider.saveFee(fee, isEdit: widget.isEdit);
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'Fee saved' : provider.errorMessage ?? 'Failed')),
    );
    if (success) context.go(_returnRoute);
  }

  @override
  Widget build(BuildContext context) {
    if (_init || _loading) return const LoadingWidget();
    final students = context.watch<StudentProvider>().pickerStudents;

    return Scaffold(
      appBar: CustomAppBar(
        title: widget.isEdit ? 'Edit Fee' : 'Assign Fee',
        onBackPressed: () => context.go(_returnRoute),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModuleHeader(
                title: widget.isEdit ? 'Edit Fee' : 'Assign Fee',
                subtitle: 'Student fee record',
                showBackButton: false,
              ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: AdaptiveFormGrid(
                  children: [
                    CustomDropdown<int>(
                      label: 'Student',
                      value: _studentId,
                      items: students.where((s) => s.id != null).map((s) => s.id!).toList(),
                      itemLabelBuilder: (id) {
                        final s = students.firstWhere((st) => st.id == id);
                        return '${s.firstName} ${s.lastName ?? ''} (${s.admissionNo ?? s.studentId ?? id})';
                      },
                      onChanged: widget.isEdit
                          ? (_) {}
                          : (v) => setState(() => _studentId = v),
                      required: true,
                    ),
                    CustomDropdown<String>(
                      label: 'Fee Type',
                      value: _feeType,
                      items: _feeTypes,
                      itemLabelBuilder: (v) => v,
                      onChanged: (v) => setState(() => _feeType = v),
                    ),
                    CustomTextField(
                      label: 'Amount',
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      required: true,
                      validator: (v) => double.tryParse(v ?? '') == null ? 'Invalid amount' : null,
                    ),
                    CustomTextField(
                      label: 'Discount',
                      controller: _discountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        final discount = double.tryParse(value ?? '') ?? 0;
                        final amount = double.tryParse(_amountController.text) ?? 0;
                        if (discount < 0 || discount > amount) {
                          return 'Discount must be between 0 and the fee amount';
                        }
                        return null;
                      },
                    ),
                    CustomDatePicker(
                      label: 'Due Date',
                      selectedDate: _dueDate,
                      onDateSelected: (d) => setState(() => _dueDate = d),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                OutlinedButton(
                    onPressed: () => context.go(_returnRoute),
                    child: const Text('Cancel')),
                const SizedBox(width: AppTokens.space16),
                PrimaryButton(
                    label: widget.isEdit ? 'Update' : 'Save',
                    onPressed: _submit),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
}
