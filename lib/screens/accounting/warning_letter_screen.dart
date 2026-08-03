import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../models/student_due_summary.dart';
import '../../providers/accounting_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/student_provider.dart';
import '../../repositories/parent_repository.dart';
import '../../repositories/student_repository.dart';
import '../../repositories/user_repository.dart';
import '../../themes/app_theme.dart';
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
    text: 'Fee Payment Overdue - Final Warning',
  );
  final _contentController = TextEditingController();
  final _categoryController = TextEditingController(text: 'Fee Warning');
  final Set<int> _selectedStudentIds = {};
  final _priorities = const ['Low', 'Medium', 'High', 'Urgent'];

  String _priority = 'High';
  DateTime _warningDate = DateTime.now();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final studentProvider = context.read<StudentProvider>();
      final accountingProvider = context.read<AccountingProvider>();

      await studentProvider.fetchStudents();
      await accountingProvider.fetchOverdueStudents();
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _contentController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  List<StudentDueSummary> _selectedStudents(List<StudentDueSummary> overdue) {
    return overdue
        .where((summary) => _selectedStudentIds.contains(summary.studentId))
        .toList();
  }

  void _toggleStudent(
    StudentDueSummary summary,
    bool selected,
    List<StudentDueSummary> overdue,
  ) {
    setState(() {
      if (selected) {
        _selectedStudentIds.add(summary.studentId);
      } else {
        _selectedStudentIds.remove(summary.studentId);
      }
      _ensureDefaultContent(_selectedStudents(overdue));
    });
  }

  void _selectAll(List<StudentDueSummary> overdue) {
    setState(() {
      _selectedStudentIds
        ..clear()
        ..addAll(overdue.map((summary) => summary.studentId));
      _ensureDefaultContent(_selectedStudents(overdue));
    });
  }

  void _clearAll() {
    setState(() {
      _selectedStudentIds.clear();
      _ensureDefaultContent(const []);
    });
  }

  void _ensureDefaultContent(List<StudentDueSummary> selected) {
    if (_contentController.text.trim().isNotEmpty &&
        !_contentController.text.startsWith('Dear Parent/Guardian')) {
      return;
    }
    _contentController.text = _defaultMessage(selected);
  }

  String _defaultMessage(List<StudentDueSummary> selected) {
    if (selected.isEmpty) {
      return 'Dear Parent/Guardian,\n\n'
          'This is to inform you that your child has an outstanding fee balance. '
          'Please settle the dues immediately to avoid further action.\n\n'
          'Regards,\nSchool Administration';
    }

    if (selected.length == 1) {
      final summary = selected.first;
      return 'Dear Parent/Guardian of ${summary.studentName},\n\n'
          'This is to inform you that an outstanding fee balance of '
          'Rs. ${summary.totalDue.toStringAsFixed(0)} remains unpaid. '
          '${summary.overdueFeeCount} fee record(s) are critically overdue '
          '(oldest due: ${summary.oldestDueDate ?? 'N/A'}).\n\n'
          'Please settle the dues immediately to avoid further action. '
          'Contact the school accounts office for assistance.\n\n'
          'Regards,\nSchool Administration';
    }

    return 'Dear Parent/Guardian,\n\n'
        'This is to inform you that an outstanding fee balance remains unpaid '
        'for the selected student account. Please settle the dues immediately '
        'to avoid further action. Contact the school accounts office for assistance.\n\n'
        'Regards,\nSchool Administration';
  }

  Future<void> _previewAndConfirmSend(List<StudentDueSummary> overdue) async {
    if (!_formKey.currentState!.validate()) return;
    final selected = _selectedStudents(overdue);
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one overdue student'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Preview Warning Notification'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _previewLine('Students', '${selected.length} selected'),
                _previewLine('Title', _subjectController.text.trim()),
                _previewLine('Category', _categoryController.text.trim()),
                _previewLine('Priority', _priority),
                _previewLine('Date', DateTimeHelper.formatDate(_warningDate)),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Message',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(_contentController.text.trim()),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Recipients',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                ...selected.map(
                  (summary) => Text(
                    '• ${summary.studentName} — Rs. ${summary.totalDue.toStringAsFixed(0)} due',
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: const Icon(Icons.send_rounded),
            label: const Text('Send Warning'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _sendWarnings(selected);
    }
  }

  Widget _previewLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Future<void> _sendWarnings(List<StudentDueSummary> selected) async {
    if (_isSending) return;
    setState(() => _isSending = true);

    final accounting = context.read<AccountingProvider>();
    final notificationProvider = context.read<NotificationProvider>();
    final studentRepository = StudentRepository();
    final parentRepository = ParentRepository();
    final userRepository = UserRepository();
    var savedWarnings = 0;
    var failedWarnings = 0;
    final targetTokens = <String>{};

    try {
      for (final summary in selected) {
        final saved = await accounting.saveWarningLetter(
          studentId: summary.studentId,
          subject: _subjectController.text.trim(),
          content: _contentController.text.trim(),
          overdueAmount: summary.totalDue,
          generatedDate: _warningDate,
        );
        if (saved) {
          savedWarnings++;
        } else {
          failedWarnings++;
        }

        final student = await studentRepository.getStudentById(
          summary.studentId,
        );
        if (student?.email != null && student!.email!.trim().isNotEmpty) {
          final user = await userRepository.getUserByEmail(student.email!);
          if (user?.id != null) targetTokens.add('user:${user!.id}');
        }
        if (student?.parentId != null) {
          final parent = await parentRepository.getParentById(
            student!.parentId!,
          );
          if (parent?.email != null && parent!.email!.trim().isNotEmpty) {
            final parentUser = await userRepository.getUserByEmail(
              parent.email!,
            );
            if (parentUser?.id != null) {
              targetTokens.add('user:${parentUser!.id}');
            }
          }
        }
      }

      final notificationOk = await notificationProvider.addNotification(
        AppNotification(
          id: '',
          title: _subjectController.text.trim(),
          description: _contentController.text.trim(),
          category: _categoryController.text.trim(),
          targetUsers: targetTokens.isEmpty
              ? selected.map((s) => 'student:${s.studentId}').join(',')
              : targetTokens.join(','),
          priority: _priority,
          expiryDate: null,
          createdBy: 'School Administration',
          createdDate: _warningDate,
        ),
      );

      if (!mounted) return;
      final message = notificationOk
          ? 'Sent warning notification to ${selected.length} student account(s). Saved $savedWarnings warning record(s).'
          : 'Saved $savedWarnings warning record(s), but notification sending failed.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failedWarnings > 0 ? '$message Failed: $failedWarnings.' : message,
          ),
          backgroundColor: notificationOk ? Colors.green : AppTheme.errorRed,
        ),
      );

      if (notificationOk) {
        setState(() => _selectedStudentIds.clear());
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Warning send failed: $error'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Widget _selectionActions(List<StudentDueSummary> overdue) {
    final selectedCount = _selectedStudentIds.length;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: overdue.isEmpty ? null : () => _selectAll(overdue),
          icon: const Icon(Icons.done_all_rounded),
          label: const Text('Select All'),
        ),
        OutlinedButton.icon(
          onPressed: selectedCount == 0 ? null : _clearAll,
          icon: const Icon(Icons.clear_all_rounded),
          label: const Text('Clear All'),
        ),
        Chip(
          avatar: const Icon(Icons.groups_rounded, size: 18),
          label: Text('$selectedCount selected'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final accounting = context.watch<AccountingProvider>();
    final overdue = accounting.overdueStudents;
    final selected = _selectedStudents(overdue);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Warning Letter'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ModuleHeader(
                title: 'Issue Warning',
                subtitle:
                    'Send warning notifications to students with critically overdue fees',
              ),
              const SizedBox(height: AppSpacing.xl),
              if (accounting.isLoading && overdue.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (overdue.isEmpty)
                const EmptyState(
                  icon: Icons.check_circle_outline,
                  title: 'No critically overdue students',
                  message:
                      'All student fee accounts are within acceptable limits',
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
                        _selectionActions(overdue),
                        const SizedBox(height: AppSpacing.md),
                        ...overdue.map((summary) {
                          final isSelected = _selectedStudentIds.contains(
                            summary.studentId,
                          );
                          return CheckboxListTile(
                            value: isSelected,
                            selected: isSelected,
                            selectedTileColor: AppTheme.warning.withValues(
                              alpha: 0.1,
                            ),
                            secondary: const Icon(
                              Icons.warning_amber,
                              color: AppTheme.warning,
                            ),
                            title: Text(summary.studentName),
                            subtitle: Text(
                              'Due: Rs. ${summary.totalDue.toStringAsFixed(0)} · '
                              '${summary.overdueFeeCount} overdue fee(s)',
                            ),
                            onChanged: (value) => _toggleStudent(
                              summary,
                              value ?? false,
                              overdue,
                            ),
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
                          label: 'Warning Title',
                          hint: 'e.g. Fee Payment Overdue',
                          required: true,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Title is required'
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AdaptiveFormGrid(
                          children: [
                            CustomTextField(
                              controller: _categoryController,
                              label: 'Category',
                              hint: 'e.g. Fee Warning',
                              required: true,
                              validator: (value) =>
                                  value == null || value.trim().isEmpty
                                  ? 'Category is required'
                                  : null,
                            ),
                            CustomDropdown<String>(
                              label: 'Priority',
                              value: _priority,
                              items: _priorities,
                              itemLabelBuilder: (value) => value,
                              onChanged: (value) =>
                                  setState(() => _priority = value ?? 'High'),
                            ),
                            CustomDatePicker(
                              label: 'Warning Date',
                              selectedDate: _warningDate,
                              onDateSelected: (date) =>
                                  setState(() => _warningDate = date),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        CustomTextField(
                          controller: _contentController,
                          label: 'Warning Message',
                          hint: selected.isEmpty
                              ? 'Select students above to auto-generate content...'
                              : 'Edit message before sending...',
                          maxLines: 8,
                          required: true,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Message is required'
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        PrimaryButton(
                          label: 'Send Warning Notification',
                          icon: Icons.send_rounded,
                          isLoading: _isSending,
                          onPressed: _isSending
                              ? null
                              : () => _previewAndConfirmSend(overdue),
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
      ),
    );
  }
}
