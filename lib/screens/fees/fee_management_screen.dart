import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/fee_model.dart';
import '../../providers/providers.dart' hide NoticeProvider, TimetableProvider;
import '../../providers/fee_provider.dart';
import '../../providers/student_provider.dart';
import '../../repositories/payment_repository.dart';
import '../../services/fee_voucher_pdf_service.dart';
import '../../services/fee_service.dart';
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
          'Record payment of ${context.read<SchoolSettingsProvider>().formatCurrency(fee.amount)} for '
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
    if (success) {
      await context.read<StudentProvider>().refreshFeeStatuses();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Payment recorded' : provider.errorMessage ?? 'Failed',
        ),
      ),
    );
  }

  Future<void> _showPayments(FeeModel fee) async {
    final payments = await PaymentRepository().getPaymentsByFee(fee.id!);
    if (!mounted) return;
    final selectedId = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Payment history'),
        content: SizedBox(
          width: 520,
          child: payments.isEmpty
              ? const Text('No payments have been recorded for this fee.')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: payments.length,
                  itemBuilder: (context, index) {
                    final payment = payments[index];
                    return ListTile(
                      dense: true,
                      title: Text('${payment.amount.toStringAsFixed(2)} · ${payment.paymentDate ?? 'Date unavailable'}'),
                      subtitle: Text(payment.isVoided
                          ? 'Voided: ${payment.voidReason ?? 'No reason recorded'}'
                          : '${payment.paymentMethod ?? 'Method unavailable'} · ${payment.reference ?? 'No reference'}'),
                      trailing: payment.isVoided
                          ? const Chip(label: Text('Voided'))
                          : TextButton(
                              onPressed: () => Navigator.pop(dialogContext, payment.id),
                              child: const Text('Void'),
                            ),
                    );
                  },
                ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close'))],
      ),
    );
    if (selectedId == null || !mounted) return;
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Void payment'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Reason (required)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => controller.text.trim().isEmpty
                ? null
                : Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Void payment'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason == null || !mounted) return;
    try {
      await FeeService().voidPayment(paymentId: selectedId, reason: reason);
      await context.read<StudentProvider>().refreshFeeStatuses();
      await context.read<SchoolFeeProvider>().fetchAllFees(
        refresh: true,
        query: _search,
        statusFilter: _statusFilter,
        applyFilters: true,
      );
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment voided; balance recalculated')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not void payment: $error')));
    }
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
                    ...studentProvider.classes
                        .where((c) => c.id != null)
                        .map(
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
                  decoration: InputDecoration(
                    labelText: 'Tuition Fee Amount',
                    prefixText:
                        '${context.read<SchoolSettingsProvider>().currencySymbol} ',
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
                    const SnackBar(
                      content: Text('Enter a valid voucher amount'),
                    ),
                  );
                  return;
                }
                final created = await context
                    .read<SchoolFeeProvider>()
                    .generateMonthlyVouchers(
                      month: DateFormat('yyyy-MM').format(month),
                      dueDate: DateFormat('yyyy-MM-dd').format(dueDate),
                      amount: amount,
                      classId: classId,
                    );
                if (dialogContext.mounted)
                  Navigator.pop(dialogContext, created);
              },
              child: const Text('Generate'),
            ),
          ],
        ),
      ),
    );
    amountController.dispose();
    if (result == null || !mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$result new voucher(s) generated')));
    _fetchFees();
  }

  Future<void> _printMonthlyVouchers() async {
    final monthController = TextEditingController(
      text: DateFormat(
        'yyyy-MM',
      ).format(DateTime(DateTime.now().year, DateTime.now().month + 1)),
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
            onPressed: () =>
                Navigator.pop(dialogContext, monthController.text.trim()),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    monthController.dispose();
    if (month == null ||
        !RegExp(r'^\d{4}-\d{2}$').hasMatch(month) ||
        !mounted) {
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
      schoolName: settings.documentSchoolName,
      vouchers: records,
      logoBytes: settings.schoolLogoBytes,
    );
    if (!mounted) return;
    await PdfOutputService.previewThenDownload(
      bytes,
      'Fee_Vouchers_$month.pdf',
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SchoolFeeProvider>();
    final fees = provider.fees;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Fees',
              subtitle: 'Manage student fee records and payments.',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 1080;
                    final mobile = constraints.maxWidth < 600;
                    final controls = _buildToolbarControls(
                      context,
                      wide: wide,
                      mobile: mobile,
                      availableWidth: constraints.maxWidth,
                    );
                    return wide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: controls,
                          )
                        : mobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: controls,
                          )
                        : Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: controls,
                          );
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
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

  List<Widget> _buildToolbarControls(
    BuildContext context, {
    required bool wide,
    required bool mobile,
    required double availableWidth,
  }) {
    Widget search = SizedBox(
      width: wide ? null : (mobile ? availableWidth : 280),
      child: CustomTextField(
        controller: _searchController,
        hint: 'Search student or fee...',
        prefixIcon: Icons.search,
      ),
    );
    if (wide) search = Expanded(child: search);

    final status = SizedBox(
      width: mobile ? availableWidth : (wide ? 132 : 140),
      child: CustomDropdown<String?>(
        label: '',
        hint: 'All Status',
        value: _statusFilter ?? 'All Status',
        items: const <String?>['All Status', 'Paid', 'Pending', 'Unpaid'],
        itemLabelBuilder: (value) => value ?? 'All Status',
        onChanged: (value) {
          setState(() => _statusFilter = value == 'All Status' ? null : value);
          _fetchFees();
        },
      ),
    );

    Widget actionButton({
      required String label,
      required IconData icon,
      required VoidCallback onPressed,
      bool primary = false,
      double? width,
    }) => SizedBox(
      width: mobile ? availableWidth : width,
      height: 42,
      child: primary
          ? ElevatedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTokens.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radius10),
                ),
              ),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 17),
              label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: BorderSide(color: Theme.of(context).colorScheme.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radius10),
                ),
              ),
            ),
    );

    return [
      search,
      if (wide) const SizedBox(width: AppSpacing.sm),
      if (mobile) const SizedBox(height: AppSpacing.xs),
      status,
      if (wide) const SizedBox(width: AppSpacing.sm),
      if (mobile) const SizedBox(height: AppSpacing.xs),
      actionButton(
        label: 'Assign Fee',
        icon: Icons.add_rounded,
        onPressed: () => context.go('/fees/add'),
        primary: true,
        width: 146,
      ),
      if (wide) const SizedBox(width: AppSpacing.sm),
      if (mobile) const SizedBox(height: AppSpacing.xs),
      actionButton(
        label: 'Bulk Vouchers',
        icon: Icons.playlist_add_rounded,
        onPressed: _generateBulkVouchers,
        width: 150,
      ),
      if (wide) const SizedBox(width: AppSpacing.sm),
      if (mobile) const SizedBox(height: AppSpacing.xs),
      actionButton(
        label: 'Print Vouchers',
        icon: Icons.print_rounded,
        onPressed: _printMonthlyVouchers,
        width: 150,
      ),
      if (wide) const SizedBox(width: AppSpacing.sm),
      if (mobile) const SizedBox(height: AppSpacing.xs),
      actionButton(
        label: 'Refresh',
        icon: Icons.refresh_rounded,
        onPressed: _fetchFees,
        width: 112,
      ),
    ];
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
      170.0,
      112.0,
      116.0,
      68.0,
      128.0,
      144.0,
      128.0,
      112.0,
      96.0,
      106.0,
      122.0,
      96.0,
    ];

    const actionsWidth = 132.0;
    final tableWidth = widths.reduce((a, b) => a + b) + actionsWidth + 20;
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportWidth = constraints.maxWidth;
        final contentWidth = viewportWidth > tableWidth
            ? viewportWidth
            : tableWidth;
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppTokens.radius12),
            border: Border.all(color: AppTokens.border),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: contentWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildFeeHeader(context, columns, widths, actionsWidth),
                  if (fees.isEmpty)
                    _buildFeeEmptyState(context, contentWidth)
                  else
                    ...List.generate(fees.length, (index) {
                      final fee = fees[index];
                      return _buildFeeRow(
                        context,
                        provider,
                        fee,
                        index,
                        widths,
                        actionsWidth,
                      );
                    }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFeeHeader(
    BuildContext context,
    List<String> columns,
    List<double> widths,
    double actionsWidth,
  ) {
    return Container(
      height: 42,
      color: Theme.of(context).colorScheme.primary,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          for (var index = 0; index < columns.length; index++)
            SizedBox(
              width: widths[index],
              child: Text(
                columns[index].toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.25,
                ),
              ),
            ),
          SizedBox(
            width: actionsWidth,
            child: Text(
              'ACTIONS',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeeRow(
    BuildContext context,
    SchoolFeeProvider provider,
    FeeModel fee,
    int index,
    List<double> widths,
    double actionsWidth,
  ) {
    final values = [
      provider.studentName(fee.studentId),
      provider.studentIdentifier(fee.studentId),
      provider.admissionNumber(fee.studentId),
      provider.rollNumber(fee.studentId),
      provider.classSectionLabel(fee.studentId),
      provider.parentName(fee.studentId),
      provider.parentContact(fee.studentId),
      fee.feeType ?? '-',
      context.read<SchoolSettingsProvider>().formatCurrency(fee.amount),
      fee.dueDate ?? '-',
      fee.paymentDate ?? 'Not Available',
      fee.paymentStatus ?? '-',
    ];
    final status = (fee.paymentStatus ?? '-').trim();
    final paid = status.toLowerCase() == 'paid';
    final pending = status.toLowerCase() == 'pending';
    final statusColor = paid
        ? AppTokens.success
        : (pending ? AppTokens.warning : AppTokens.error);

    return Material(
      color: index.isEven
          ? Theme.of(context).colorScheme.surface
          : Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
      child: InkWell(
        onTap: () => context.go('/fees/edit/${fee.id}'),
        hoverColor: Theme.of(
          context,
        ).colorScheme.primary.withValues(alpha: 0.045),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.55),
              ),
            ),
          ),
          child: Row(
            children: [
              for (var column = 0; column < values.length; column++)
                SizedBox(
                  width: widths[column],
                  child: column == values.length - 1
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(
                                AppTokens.radiusFull,
                              ),
                            ),
                            child: Text(
                              status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: statusColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      : Text(
                          values[column],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                ),
              SizedBox(
                width: actionsWidth,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Payment history / void',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                      padding: EdgeInsets.zero,
                      onPressed: () => _showPayments(fee),
                      icon: const Icon(Icons.receipt_long_outlined, size: 17),
                    ),
                    if (!paid)
                      IconButton(
                        tooltip: 'Mark as paid',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints.tightFor(
                          width: 30,
                          height: 30,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: () => _confirmMarkPaid(fee),
                        icon: const Icon(
                          Icons.check_circle_outline,
                          size: 18,
                          color: AppTokens.success,
                        ),
                      ),
                    IconButton(
                      tooltip: 'Edit fee',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 30,
                        height: 30,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => context.go('/fees/edit/${fee.id}'),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 17,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete fee',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 30,
                        height: 30,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => _delete(fee),
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 17,
                        color: AppTokens.error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeeEmptyState(BuildContext context, double width) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.payments_outlined,
              size: 30,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              'No Fee Records Found',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              'Assign a fee to start tracking student payments.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/fees/add'),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: const Text('Assign Fee'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTokens.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
