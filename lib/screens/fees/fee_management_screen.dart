import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/fee_model.dart';
import '../../providers/providers.dart' hide NoticeProvider, TimetableProvider;
import '../../providers/fee_provider.dart';
import '../../providers/student_provider.dart';
import '../../services/fee_voucher_pdf_service.dart';
import '../../services/pdf_output_service.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/pagination_footer.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class FeeManagementScreen extends StatefulWidget {
  const FeeManagementScreen({super.key});

  @override
  State<FeeManagementScreen> createState() => _FeeManagementScreenState();
}

class _FeeManagementScreenState extends State<FeeManagementScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  String? _statusFilter;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchFees());
  }

  void _onSearchChanged() {
    setState(() => _search = _searchController.text);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _fetchFees);
  }

  void _fetchFees() {
    context.read<SchoolFeeProvider>().fetchAllFees(
      refresh: true,
      query: _search,
      statusFilter: _statusFilter,
      applyFilters: true,
    );
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _delete(FeeModel fee) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Fee'),
        content: const Text('Delete this fee record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.errorRed),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final provider = context.read<SchoolFeeProvider>();
    final success = await provider.deleteFee(fee.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Fee deleted' : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
  }

  Future<void> _confirmMarkPaid(FeeModel fee) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark as Paid'),
        content: Text(
          'Record payment of ₹${fee.amount.toStringAsFixed(0)} for '
          '${context.read<SchoolFeeProvider>().studentName(fee.studentId)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final provider = context.read<SchoolFeeProvider>();
    final success = await provider.recordPayment(fee);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Payment recorded' : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
  }

  Future<void> _generateBulkVouchers() async {
    final studentProvider = context.read<StudentProvider>();
    await studentProvider.fetchSummary();
    if (!mounted) return;
    final amountController = TextEditingController();
    var month = DateTime(DateTime.now().year, DateTime.now().month + 1);
    var dueDate = DateTime(month.year, month.month, 10);
    int? classId;
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Generate Monthly Vouchers'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Voucher Month'),
                  subtitle: Text(DateFormat('MMMM yyyy').format(month)),
                  trailing: const Icon(Icons.calendar_month),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: month,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        month = DateTime(picked.year, picked.month);
                        dueDate = DateTime(month.year, month.month, 10);
                      });
                    }
                  },
                ),
                DropdownButtonFormField<int?>(
                  value: classId,
                  decoration: const InputDecoration(labelText: 'Class'),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('All classes'),
                    ),
                    ...studentProvider.classes.where((c) => c.id != null).map(
                      (c) => DropdownMenuItem<int?>(
                        value: c.id,
                        child: Text(c.className),
                      ),
                    ),
                  ],
                  onChanged: (value) => setDialogState(() => classId = value),
                ),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tuition Fee Amount',
                    prefixText: '₹ ',
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Due Date'),
                  subtitle: Text(DateFormat('dd MMM yyyy').format(dueDate)),
                  trailing: const Icon(Icons.event),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dueDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setDialogState(() => dueDate = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final amount = double.tryParse(amountController.text.trim());
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter a valid voucher amount')),
                  );
                  return;
                }
                final created = await context.read<SchoolFeeProvider>().generateMonthlyVouchers(
                  month: DateFormat('yyyy-MM').format(month),
                  dueDate: DateFormat('yyyy-MM-dd').format(dueDate),
                  amount: amount,
                  classId: classId,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext, created);
              },
              child: const Text('Generate'),
            ),
          ],
        ),
      ),
    );
    amountController.dispose();
    if (result == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$result new voucher(s) generated')),
    );
    _fetchFees();
  }

  Future<void> _printMonthlyVouchers() async {
    final monthController = TextEditingController(
      text: DateFormat('yyyy-MM').format(
        DateTime(DateTime.now().year, DateTime.now().month + 1),
      ),
    );
    final month = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Print Monthly Vouchers'),
        content: TextField(
          controller: monthController,
          decoration: const InputDecoration(
            labelText: 'Voucher Month',
            hintText: 'YYYY-MM',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, monthController.text.trim()),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    monthController.dispose();
    if (month == null || !RegExp(r'^\d{4}-\d{2}$').hasMatch(month) || !mounted) {
      return;
    }
    final feeProvider = context.read<SchoolFeeProvider>();
    final vouchers = await feeProvider.fetchVouchersByMonth(month);
    if (!mounted) return;
    if (vouchers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No vouchers found for that month')),
      );
      return;
    }
    final students = context.read<StudentProvider>();
    final records = vouchers.map((fee) {
      final student = feeProvider.studentFor(fee.studentId);
      return FeeVoucherPdfRecord(
        studentName: student == null
            ? feeProvider.studentName(fee.studentId)
            : students.fullName(student),
        admissionNo: feeProvider.admissionNumber(fee.studentId),
        className: student == null ? '-' : students.classLabel(student),
        mobileNo: student?.mobileNo ?? '-',
        voucherMonth: fee.voucherMonth ?? month,
        dueDate: fee.dueDate ?? '-',
        amount: fee.amount.toStringAsFixed(2),
        voucherNumber: 'V-${fee.id}',
      );
    }).toList();
    final settings = context.read<SchoolSettingsProvider>();
    final bytes = await FeeVoucherPdfService.build(
      schoolName: settings.schoolName,
      vouchers: records,
      logoBytes: settings.schoolLogoBytes,
    );
    if (!mounted) return;
    await PdfOutputService.previewThenDownload(bytes, 'Fee_Vouchers_$month.pdf');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SchoolFeeProvider>();
    final fees = provider.fees;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Fee Management'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Fees',
              subtitle: 'Fee records management',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    SizedBox(
                      width: ResponsiveSize.isMobile(context)
                          ? double.infinity
                          : 240,
                      child: CustomTextField(
                        controller: _searchController,
                        hint: 'Search student or fee type...',
                        prefixIcon: Icons.search,
                      ),
                    ),
                    SizedBox(
                      width: ResponsiveSize.isMobile(context)
                          ? double.infinity
                          : 140,
                      child: CustomDropdown<String?>(
                        label: 'Status',
                        value: _statusFilter,
                        items: const [null, 'Paid', 'Pending', 'Unpaid'],
                        itemLabelBuilder: (v) => v ?? 'All',
                        onChanged: (v) {
                          setState(() => _statusFilter = v);
                          _fetchFees();
                        },
                      ),
                    ),
                    PrimaryButton(
                      label: 'Assign Fee',
                      icon: Icons.add,
                      onPressed: () => context.go('/fees/add'),
                      width: 150,
                      height: AppTokens.primaryButtonHeight,
                    ),
                    SizedBox(
                      height: AppTokens.primaryButtonHeight,
                      child: OutlinedButton.icon(
                        onPressed: _generateBulkVouchers,
                        icon: const Icon(Icons.playlist_add),
                        label: const Text('Bulk Vouchers'),
                      ),
                    ),
                    SizedBox(
                      height: AppTokens.primaryButtonHeight,
                      child: OutlinedButton.icon(
                        onPressed: _printMonthlyVouchers,
                        icon: const Icon(Icons.print),
                        label: const Text('Print Vouchers'),
                      ),
                    ),
                    SizedBox(
                      height: AppTokens.primaryButtonHeight,
                      child: OutlinedButton.icon(
                        onPressed: _fetchFees,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (provider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(AppTokens.space32),
                  child: CircularProgressIndicator(),
                ),
              )
            else ...[
              _table(provider, fees),
              PaginationFooter(
                loadedCount: provider.loadedFees,
                totalCount: provider.totalFees,
                hasMore: provider.hasMore,
                isLoadingMore: provider.isLoadingMore,
                onLoadMore: provider.loadMoreFees,
                onRefresh: _fetchFees,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _table(SchoolFeeProvider provider, List<FeeModel> fees) {
    final columns = [
      'Student',
      'Student ID',
      'Admission',
      'Roll',
      'Class/Section',
      'Parent',
      'Contact',
      'Type',
      'Amount',
      'Due',
      'Payment Date',
      'Status',
    ];
    final widths = [
      180.0,
      120.0,
      130.0,
      90.0,
      140.0,
      170.0,
      140.0,
      150.0,
      100.0,
      120.0,
      120.0,
      110.0,
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(
          children: [
            DataTableHeader(
              columns: columns,
              columnWidths: widths,
              showActions: true,
            ),
            if (fees.isEmpty)
              const EmptyState(
                icon: Icons.payments,
                title: 'No fees',
                message: 'Assign a fee to get started',
              )
            else
              ...List.generate(fees.length, (i) {
                final f = fees[i];
                return DataTableRow(
                  isEven: i.isOdd,
                  values: [
                    provider.studentName(f.studentId),
                    provider.studentIdentifier(f.studentId),
                    provider.admissionNumber(f.studentId),
                    provider.rollNumber(f.studentId),
                    provider.classSectionLabel(f.studentId),
                    provider.parentName(f.studentId),
                    provider.parentContact(f.studentId),
                    f.feeType ?? '-',
                    '${f.amount}',
                    f.dueDate ?? '-',
                    f.paymentDate ?? 'Not Available',
                    f.paymentStatus ?? '-',
                  ],
                  columnWidths: widths,
                  showActions: true,
                  onEdit: () => context.go('/fees/edit/${f.id}'),
                  onDelete: () => _delete(f),
                  onMarkPaid: f.paymentStatus != 'Paid'
                      ? () => _confirmMarkPaid(f)
                      : null,
                );
              }),
          ],
        ),
      ),
    );
  }
}
