import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/student_due_summary.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/student_provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/pdf_helper.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class WarningLetterScreen extends StatefulWidget {
  const WarningLetterScreen({super.key});

  @override
  State<WarningLetterScreen> createState() => _WarningLetterScreenState();
}

class _WarningLetterScreenState extends State<WarningLetterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController(
    text: 'Fee Payment Overdue — Final Warning',
  );
  final _contentController = TextEditingController();

  StudentDueSummary? _selectedStudent;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<StudentProvider>().fetchStudents();
      await context.read<AccountingProvider>().fetchOverdueStudents();
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _selectStudent(StudentDueSummary summary) {
    setState(() {
      _selectedStudent = summary;
      _contentController.text =
          'Dear Parent/Guardian of ${summary.studentName},\n\n'
          'This is to inform you that an outstanding fee balance of '
          '₹${summary.totalDue.toStringAsFixed(0)} remains unpaid. '
          '${summary.overdueFeeCount} fee record(s) are critically overdue '
          '(oldest due: ${summary.oldestDueDate ?? 'N/A'}).\n\n'
          'Please settle the dues immediately to avoid further action. '
          'Contact the school accounts office for assistance.\n\n'
          'Regards,\nSchool Administration';
    });
  }

  Future<void> _handleGenerate() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedStudent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a student with overdue fees'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    final accounting = context.read<AccountingProvider>();
    await accounting.saveWarningLetter(
      studentId: _selectedStudent!.studentId,
      subject: _subjectController.text,
      content: _contentController.text,
      overdueAmount: _selectedStudent!.totalDue,
    );

    final pdfData = await PdfHelper.generateWarningLetter(
      recipientName: _selectedStudent!.studentName,
      subject: _subjectController.text,
      content: _contentController.text,
      date: DateTimeHelper.formatDate(DateTime.now()),
    );
    await PdfHelper.printReceipt(pdfData);
  }

  @override
  Widget build(BuildContext context) {
    final accounting = context.watch<AccountingProvider>();
    final overdue = accounting.overdueStudents;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Issue Warning',
              subtitle: 'Generate warning letters for students with critically overdue fees',
            ),
            const SizedBox(height: AppSpacing.xl),
            if (accounting.isLoading && overdue.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
            else if (overdue.isEmpty)
              const EmptyState(
                icon: Icons.check_circle_outline,
                title: 'No critically overdue students',
                message: 'All student fee accounts are within acceptable limits',
              )
            else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Students with critically overdue balances',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...overdue.map((summary) {
                        final selected = _selectedStudent?.studentId == summary.studentId;
                        return ListTile(
                          selected: selected,
                          selectedTileColor: AppTheme.warning.withValues(alpha: 0.1),
                          leading: const Icon(Icons.warning_amber, color: AppTheme.warning),
                          title: Text(summary.studentName),
                          subtitle: Text(
                            'Due: ₹${summary.totalDue.toStringAsFixed(0)} · '
                            '${summary.overdueFeeCount} overdue fee(s)',
                          ),
                          trailing: selected
                              ? const Icon(Icons.check_circle, color: AppTheme.primaryBlue)
                              : null,
                          onTap: () => _selectStudent(summary),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: _subjectController,
                        label: 'Subject',
                        hint: 'e.g. Fee Payment Overdue',
                        required: true,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        controller: _contentController,
                        label: 'Letter Content',
                        hint: 'Select a student above to auto-generate content...',
                        maxLines: 8,
                        required: true,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: 'Generate & Print',
                        onPressed: _handleGenerate,
                        width: double.infinity,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
