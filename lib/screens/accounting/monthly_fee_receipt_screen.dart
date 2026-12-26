import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/parent_model.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/providers.dart' show SchoolSettingsProvider;
import '../../repositories/parent_repository.dart';
import '../../themes/app_theme.dart';
import '../../utils/pdf_helper.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../services/pdf_output_service.dart';
import '../../services/settings_service.dart';
import '../../services/fee_service.dart';

class MonthlyFeeReceiptScreen extends StatefulWidget {
  const MonthlyFeeReceiptScreen({super.key});

  @override
  State<MonthlyFeeReceiptScreen> createState() =>
      _MonthlyFeeReceiptScreenState();
}

class _MonthlyFeeReceiptScreenState extends State<MonthlyFeeReceiptScreen> {
  final _studentIdController = TextEditingController();
  final _receivedController = TextEditingController();
  final _receivedByController = TextEditingController();
  final _studentLookupFocusNode = FocusNode();
  final _parentRepository = ParentRepository();
  ParentModel? _lookedUpParent;
  String _paymentMethod = 'Cash';
  final List<String> _paymentMethods = const [
    'Cash',
    'Bank Transfer',
    'Cheque',
    'Online',
  ];
  bool _isSearching = false;
  bool _isProcessingPdf = false;
  String? _lookupMessage;
  bool _lookupMessageIsError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().fetchStudents();
    });
  }

  @override
  void dispose() {
    _studentLookupFocusNode.dispose();
    _studentIdController.dispose();
    _receivedController.dispose();
    _receivedByController.dispose();
    super.dispose();
  }

  Future<void> _lookupStudent() async {
    if (_isSearching) return;
    final id = _studentIdController.text.trim();
    if (id.isEmpty) {
      setState(() {
        _lookupMessage = 'Enter a student ID or admission number to search.';
        _lookupMessageIsError = true;
      });
      _studentLookupFocusNode.requestFocus();
      return;
    }
    final accountingProvider = context.read<AccountingProvider>();
    _studentLookupFocusNode.unfocus();
    setState(() {
      _isSearching = true;
      _lookupMessage = null;
      _lookupMessageIsError = false;
    });
    try {
      final student = await accountingProvider.lookupStudent(id);
      if (!mounted) return;
      if (student == null) {
        _receivedController.clear();
        _lookedUpParent = null;
        setState(() {
          _lookupMessage =
              'No student found for "$id". Check the ID and try again.';
          _lookupMessageIsError = true;
        });
        return;
      }
      ParentModel? parent;
      if (student.parentId != null) {
        parent = await _parentRepository.getParentById(student.parentId!);
      }
      if (!mounted) return;
      final finance = accountingProvider.selectedStudentFinance;
      if (finance != null && mounted) {
        // Show amount already paid; remaining balance is computed from gross total.
        _receivedController.text = finance.pendingPaid > 0
            ? finance.pendingPaid.toStringAsFixed(0)
            : '';
      }
      setState(() {
        _lookedUpParent = parent;
        _lookupMessage = 'Student found. Receipt preview is ready.';
        _lookupMessageIsError = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _lookupMessage = 'Could not complete the lookup. Please try again.';
        _lookupMessageIsError = true;
      });
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _handlePrint({bool download = false}) async {
    if (_isProcessingPdf) return;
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

    setState(() => _isProcessingPdf = true);
    final totalGross = finance.totalGross;
    try {
      final received =
          double.tryParse(_receivedController.text) ?? finance.pendingPaid;
      final remaining = (totalGross - received).clamp(0, double.infinity);
      final now = DateTime.now();
      final monthLabel = '${_monthName(now.month)} ${now.year}';
      final receiptNumber = _receiptNumber(student, now);
      final parentName = _parentName(student);
      final parentContact = _parentContact();
      final primaryFee = _primaryFee(finance);
        final studentStatus = student.id == null
          ? null
          : (await FeeService().studentStatuses([student.id!]))[student.id];
      final fileName =
          'FeeSlip_${_safeFileToken(studentProvider.classLabel(student))}_Roll${_safeFileToken(student.rollNo ?? student.id?.toString() ?? 'student')}_${_safeFileToken(monthLabel)}.pdf';

      final pdfData = await PdfHelper.generateFeeReceipt(
        receiptNumber: receiptNumber,
        studentName: studentProvider.fullName(student),
        className: studentProvider.classLabel(student),
        fatherName: parentName,
        parentContact: parentContact,
        studentId: student.studentId ?? student.id?.toString(),
        admissionNo: student.admissionNo,
        rollNo: student.rollNo,
        section: _sectionLabel(student),
        month: monthLabel,
        feeType: primaryFee?.feeType ?? 'Monthly Fee',
        monthFee: finance.monthFeeGross,
        previousDues: finance.previousDuesGross,
        totalDues: totalGross,
        received: received,
        remainingDues: remaining.toDouble(),
        discount: 0,
        fine: 0,
        dueDate: primaryFee?.dueDate ?? 'Not Available',
        paymentDate:
            primaryFee?.paymentDate ??
            DateTimeHelper.formatDate(DateTime.now()),
        paymentStatus: studentStatus ?? 'Pending',
        paymentMethod: _paymentMethod,
        date: DateTimeHelper.formatDate(DateTime.now()),
        receivedBy: _receivedByController.text.trim(),
        schoolName: settingsProvider.documentSchoolName,
        schoolAddress: settingsProvider.schoolAddress,
        schoolPhone: settingsProvider.schoolPhone,
        logoBytes: settingsProvider.schoolLogoBytes,
      );

      if (download) {
        final result = await PdfHelper.downloadPdf(pdfData, fileName: fileName);
        if (!mounted) return;
        if (result == null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Download cancelled')));
        } else {
          _showSavedPdfDialog(result);
        }
      } else {
        await PdfOutputService.preview(pdfData, fileName);
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not create the PDF. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isProcessingPdf = false);
    }
  }

  String _receiptNumber(dynamic student, DateTime dateTime) {
    String two(int value) => value.toString().padLeft(2, '0');
    final studentToken = _safeFileToken(
      student.admissionNo?.toString().isNotEmpty == true
          ? student.admissionNo.toString()
          : student.id?.toString() ?? 'student',
    ).toUpperCase();
    return 'RCP-${dateTime.year}${two(dateTime.month)}${two(dateTime.day)}-$studentToken';
  }

  String _safeFileToken(String value) {
    final safe = value.trim().replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_');
    return safe.isEmpty ? 'student' : safe;
  }

  String _parentName(dynamic student) {
    final parentFather = _lookedUpParent?.fatherName?.trim();
    if (parentFather != null && parentFather.isNotEmpty) return parentFather;
    final studentFather = student?.fatherName?.trim();
    if (studentFather != null && studentFather.isNotEmpty) {
      return studentFather;
    }
    return 'Not Available';
  }

  String _parentContact() {
    final phone = _lookedUpParent?.phone?.trim();
    if (phone != null && phone.isNotEmpty) return phone;
    final emergency = _lookedUpParent?.emergencyContact?.trim();
    if (emergency != null && emergency.isNotEmpty) return emergency;
    return 'Not Available';
  }

  dynamic _primaryFee(dynamic finance) {
    try {
      if (finance.pendingFees.isNotEmpty) return finance.pendingFees.first;
    } catch (_) {}
    return null;
  }

  String _sectionLabel(dynamic student) {
    final sectionId = student?.sectionId;
    if (sectionId == null) return 'Not Available';
    return sectionId.toString();
  }

  void _showSavedPdfDialog(PdfSaveResult result) {
    PdfOutputService.showSavedSnackBar(context, result);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Receipt saved'),
        content: SelectableText(result.filePath),
        actions: [
          TextButton.icon(
            onPressed: () => PdfOutputService.openFolder(result.folderPath),
            icon: const Icon(Icons.folder_open),
            label: const Text('Open Folder'),
          ),
          TextButton.icon(
            onPressed: () => PdfOutputService.openFile(result.filePath),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('Open File'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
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

    return Scaffold(
      appBar: const CustomAppBar(title: 'Monthly Fee Receipt'),
      body: SingleChildScrollView(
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
                child: _buildLookupSection(),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildReceiptPreview(
              context,
              student,
              studentProvider,
              finance,
              settingsProvider,
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                PrimaryButton(
                  label: 'Print Receipt',
                  isLoading: _isProcessingPdf,
                  onPressed: student != null && !_isProcessingPdf
                      ? () => _handlePrint()
                      : null,
                  width: 150,
                ),
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: student != null
                        ? (_isProcessingPdf
                              ? null
                              : () => _handlePrint(download: true))
                        : null,
                    icon: const Icon(Icons.download),
                    label: const Text('Download PDF'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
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
      hint: 'Search student',
      prefixIcon: Icons.search,
      onSubmitted: (_) => _lookupStudent(),
    );
    final lookupButton = PrimaryButton(
      label: 'Lookup',
      icon: Icons.search,
      isLoading: _isSearching,
      onPressed: _isSearching ? null : _lookupStudent,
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
                    isLoading: _isSearching,
                    onPressed: _isSearching ? null : _lookupStudent,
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
        if (_isSearching || _lookupMessage != null) ...[
          const SizedBox(height: AppSpacing.sm),
          _buildLookupMessage(),
        ],
      ],
    );
  }

  Widget _buildLookupMessage() {
    final color = _isSearching
        ? AppTheme.textSecondary
        : _lookupMessageIsError
        ? AppTheme.errorRed
        : Colors.green;
    return Row(
      children: [
        if (_isSearching)
          const SizedBox(
            width: 16,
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
            _isSearching ? 'Looking up student...' : _lookupMessage ?? '',
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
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

    final studentName = student != null
        ? studentProvider.fullName(student)
        : '';
    final className = student != null
        ? studentProvider.classLabel(student)
        : '';
    final fatherName = student != null ? _parentName(student) : '';
    final parentContact = student != null ? _parentContact() : '';
    final monthFee = finance?.monthFeeGross ?? 0;
    final previousDues = finance?.previousDuesGross ?? 0;
    final totalGross = finance?.totalGross ?? 0;
    final primaryFee = _primaryFee(finance);
    final received =
        double.tryParse(_receivedController.text) ?? finance?.pendingPaid ?? 0;
    final remaining = totalGross > 0
        ? (totalGross - received).clamp(0, double.infinity)
        : 0;
    final receiptNumber = student != null
        ? _receiptNumber(student, DateTime.now())
        : 'RCP-Preview';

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
                  child: Image.memory(
                    settingsProvider.schoolLogoBytes!,
                    height: 60,
                  ),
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
            const SizedBox(height: 8),
            Text(
              'Receipt Preview',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: secondaryTextColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            _receiptSectionHeading(context, 'Student & Parent Details'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'RECEIPT #: $receiptNumber',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Text(
                    'DATE: ${DateTimeHelper.formatDate(DateTime.now())}',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'STUDENT NAME',
              studentName,
              'CLASS',
              className,
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'FATHER NAME',
              fatherName,
              'PARENT CONTACT',
              parentContact,
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'ADMISSION NO',
              student?.admissionNo ?? '-',
              'ROLL NO',
              student?.rollNo ?? '-',
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'STUDENT ID',
              student?.studentId ?? student?.id?.toString() ?? '-',
              'SECTION',
              student != null ? _sectionLabel(student) : 'Not Available',
            ),
            const SizedBox(height: 24),
            _receiptSectionHeading(context, 'Fee & Payment Details'),
            const SizedBox(height: 12),
            _receiptRow(
              context,
              'FEE MONTH',
              '${_monthName(DateTime.now().month)} ${DateTime.now().year}',
              'FEE TYPE',
              primaryFee?.feeType ?? 'Monthly Fee',
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              "CURRENT FEE",
              monthFee > 0 ? SettingsService().formatCurrency(monthFee) : '',
              'PREVIOUS DUES',
              previousDues > 0
                  ? SettingsService().formatCurrency(previousDues)
                  : '',
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'TOTAL AMOUNT',
              totalGross > 0
                  ? SettingsService().formatCurrency(totalGross)
                  : '',
              'PAID AMOUNT',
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
              'REMAINING AMOUNT',
              totalGross > 0 ? SettingsService().formatCurrency(remaining) : '',
              'PAYMENT STATUS',
              remaining <= 0 && totalGross > 0 ? 'Paid' : 'Partial',
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'DISCOUNT',
              SettingsService().formatCurrency(0),
              'FINE',
              SettingsService().formatCurrency(0),
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'DUE DATE',
              primaryFee?.dueDate ?? 'Not Available',
              'PAYMENT DATE',
              primaryFee?.paymentDate ??
                  DateTimeHelper.formatDate(DateTime.now()),
            ),
            const SizedBox(height: 16),
            _receiptRow(
              context,
              'PAYMENT METHOD',
              '',
              'RECEIPT #',
              receiptNumber,
              firstChild: DropdownButtonFormField<String>(
                key: ValueKey(
                  'fee-payment-$_paymentMethod-${_paymentMethods.toSet().join(",")}',
                ),
                initialValue: _paymentMethods.contains(_paymentMethod)
                    ? _paymentMethod
                    : null,
                isExpanded: true,
                decoration: const InputDecoration(
                  isDense: true,
                  border: UnderlineInputBorder(),
                ),
                items: _paymentMethods
                    .toSet()
                    .map(
                      (method) => DropdownMenuItem<String>(
                        value: method,
                        child: Text(method, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: _paymentMethods.isEmpty
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(() => _paymentMethod = value);
                      },
              ),
            ),
            const SizedBox(height: 24),
            _receiptSectionHeading(context, 'Authorization'),
            const SizedBox(height: 12),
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
    final isNarrow = MediaQuery.sizeOf(context).width < 680;

    final first = _receiptField(context, label1, value1, firstChild, textColor);
    final second = label2 == null
        ? null
        : _receiptField(context, label2, value2 ?? '', secondChild, textColor);

    if (isNarrow || second == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          first,
          if (second != null) ...[const SizedBox(height: 12), second],
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: first),
        const SizedBox(width: 16),
        Expanded(child: second),
      ],
    );
  }

  Widget _receiptSectionHeading(BuildContext context, String title) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  Widget _receiptField(
    BuildContext context,
    String label,
    String value,
    Widget? child,
    Color textColor,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 96, maxWidth: 132),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child:
              child ??
              Text(
                value.isEmpty ? '-' : value,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
        ),
      ],
    );
  }
}
