import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/promotion_model.dart';
import '../../models/student_model.dart';
import '../../providers/student_provider.dart';
import '../../providers/providers.dart';
import '../../repositories/admission_repository.dart';
import '../../repositories/family_repository.dart';
import '../../repositories/promotion_repository.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';
import '../../services/pdf_service.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StudentProvider>().fetchStudents();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() => _searchQuery = _searchController.text);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<StudentProvider>().fetchStudents(
          refresh: true,
          query: _searchQuery.trim(),
        );
      }
    });
  }

  String _fullName(StudentModel student) {
    final lastName = student.lastName?.trim();
    return lastName == null || lastName.isEmpty
        ? student.firstName
        : '${student.firstName} $lastName';
  }

  void _handleEdit(StudentModel student) {
    if (student.id == null) return;
    final fromAdministrator =
        GoRouterState.of(context).uri.queryParameters['from'] ==
        'administrator';
    context.go(
      '/students/edit/${student.id}'
      '${fromAdministrator ? '?from=administrator' : ''}',
    );
  }

  Future<void> _handleDelete(StudentModel student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete ${_fullName(student)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.errorRed),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<StudentProvider>();
    final success = await provider.deleteStudent(student.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? provider.lastDeleteArchived
                    ? 'Student marked inactive; history was kept'
                    : 'Student deleted successfully'
              : provider.errorMessage ?? 'Failed to delete student',
        ),
      ),
    );
  }

  Future<void> _showStudentDetails(
    StudentModel student,
    StudentProvider provider,
  ) async {
    final id = student.id;
    if (id == null) return;
    final admissionRepository = AdmissionRepository();
    final admissionHistory = await admissionRepository.getAdmissionHistory(id);
    final withdrawalHistory = await admissionRepository.getWithdrawalHistory(
      id,
    );
    final promotionHistory = await PromotionRepository().getPromotionsByStudent(
      id,
    );
    final familyMembers = student.familyId == null
        ? <Map<String, Object?>>[]
        : await FamilyRepository().siblings(student.familyId!);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_fullName(student)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _detailRow('Student ID', student.studentId),
              _detailRow('Admission No', student.admissionNo),
              _detailRow('Roll No', student.rollNo),
              _detailRow('Class', provider.classLabel(student)),
              _detailRow('Father', student.fatherName),
              _detailRow('Mother', student.motherName),
              _detailRow('Mother SNIC', student.motherNic),
              _detailRow('Gender', student.gender),
              _detailRow('Email', student.email),
              _detailRow('Previous School', student.previousSchool),
              _detailRow('Previous Class', student.previousClass),
              _detailRow('Fee Status', student.feeStatus),
              _detailRow('Status', provider.statusLabel(student)),
              _historySection(
                'Admission History',
                admissionHistory
                    .map(
                      (row) => '${row['admission_date']} · '
                          '${row['admission_type']} · ${row['session'] ?? '-'} · '
                          '${row['status']}',
                    )
                    .toList(),
              ),
              _historySection(
                'Promotion History',
                promotionHistory
                    .map(
                      (item) => '${item.oldClass} → ${item.newClass} · '
                          '${item.promotedDate.split('T').first}',
                    )
                    .toList(),
              ),
              _historySection(
                'Family Links',
                familyMembers
                    .where((row) => row['id'] != id)
                    .map(
                      (row) => '${row['first_name']} ${row['last_name'] ?? ''}'
                          ' · ${row['student_id'] ?? row['admission_no'] ?? '-'}'
                          ' · ${row['class_name'] ?? '-'}',
                    )
                    .toList(),
              ),
              _historySection(
                'Withdrawal History',
                withdrawalHistory
                    .map(
                      (row) => '${row['withdrawal_date']} · ${row['reason']}'
                          '${row['destination_school'] == null ? '' : ' · ${row['destination_school']}'}',
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        actions: [
          Wrap(
            spacing: AppTokens.space8,
            runSpacing: AppTokens.space8,
            alignment: WrapAlignment.end,
            children: [
              if (student.status == 1)
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _recordWithdrawal(student);
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Withdraw'),
                ),
              TextButton.icon(
                onPressed: () => _printStudentProfile(
                  student: student,
                  classLabel: provider.classLabel(student),
                  admissionHistory: admissionHistory,
                  promotionHistory: promotionHistory,
                  withdrawalHistory: withdrawalHistory,
                  familyMembers: familyMembers,
                ),
                icon: const Icon(Icons.print_outlined),
                label: const Text('Print Profile'),
              ),
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _handleEdit(student);
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _historySection(String title, List<String> entries) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppTokens.space4),
          if (entries.isEmpty)
            const Text('No records')
          else
            ...entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space4),
                child: Text(entry),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _printStudentProfile({
    required StudentModel student,
    required String classLabel,
    required List<Map<String, Object?>> admissionHistory,
    required List<PromotionModel> promotionHistory,
    required List<Map<String, Object?>> withdrawalHistory,
    required List<Map<String, Object?>> familyMembers,
  }) async {
    try {
      await PdfService.generateStudentProfile(
        student: student,
        classLabel: classLabel,
        schoolName: context.read<SchoolSettingsProvider>().documentSchoolName,
        admissionHistory: admissionHistory,
        promotionHistory: promotionHistory,
        withdrawalHistory: withdrawalHistory,
        familyMembers: familyMembers,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not print the student profile')),
      );
    }
  }

  Future<void> _recordWithdrawal(StudentModel student) async {
    final provider = context.read<StudentProvider>();
    final reasonController = TextEditingController();
    final destinationController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record Student Withdrawal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(labelText: 'Reason *'),
              maxLines: 2,
            ),
            const SizedBox(height: AppTokens.space12),
            TextField(
              controller: destinationController,
              decoration: const InputDecoration(
                labelText: 'Destination School',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Record Withdrawal'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      reasonController.dispose();
      destinationController.dispose();
      return;
    }
    if (reasonController.text.trim().isEmpty) {
      reasonController.dispose();
      destinationController.dispose();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a withdrawal reason')),
        );
      }
      return;
    }
    try {
      await AdmissionRepository().withdrawStudent(
        studentId: student.id!,
        reason: reasonController.text,
        withdrawalDate: DateTime.now(),
        destinationSchool: destinationController.text,
      );
      await provider.fetchStudents(
        refresh: true,
        query: _searchQuery.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Student withdrawal recorded')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not record withdrawal: $error')),
        );
      }
    } finally {
      reasonController.dispose();
      destinationController.dispose();
    }
  }

  Widget _detailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value?.isNotEmpty == true ? value : '-'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StudentProvider>();
    final students = provider.students;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Student Directory',
            subtitle: provider.isLoading
                ? 'Loading students...'
                : '${provider.students.length} registered students',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          if (provider.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                provider.errorMessage!,
                style: const TextStyle(color: AppTheme.errorRed),
              ),
            ),
          if (provider.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: CircularProgressIndicator(),
              ),
            )
          else
            _buildStudentTable(provider, students),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: ResponsiveSize.isMobile(context) ? double.infinity : 300,
              child: CustomTextField(
                controller: _searchController,
                hint: 'Search by name, ID, or admission no...',
                prefixIcon: Icons.search,
              ),
            ),
            PrimaryButton(
              label: 'Add Student',
              onPressed: () => context.go('/administrator/add-student'),
              icon: Icons.add_rounded,
              width: ResponsiveSize.isMobile(context) ? double.infinity : null,
            ),
            OutlinedButton.icon(
              onPressed: () => context.read<StudentProvider>().fetchStudents(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentTable(
    StudentProvider provider,
    List<StudentModel> students,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = ResponsiveSize.isMobile(context);
          final columns = isMobile
              ? ['ID', 'Name', 'Class']
              : ['ID', 'Name', 'Class', 'Parent', 'Status'];
          final widths = isMobile
              ? [118.0, 220.0, 132.0]
              : [142.0, 220.0, 156.0, 174.0, 96.0];

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: widths.reduce((a, b) => a + b) + 24,
                maxWidth: constraints.maxWidth,
              ),
              child: Column(
                children: [
                  DataTableHeader(
                    columns: columns,
                    columnWidths: widths,
                    showActions: true,
                  ),
                  if (students.isEmpty)
                    const EmptyState(
                      icon: Icons.person_search_rounded,
                      title: 'No students found',
                      message: 'Try adjusting your search query',
                    )
                  else
                    ...List.generate(students.length, (index) {
                      final student = students[index];
                      final values = isMobile
                          ? [
                              student.studentId ?? student.admissionNo ?? '-',
                              _fullName(student),
                              provider.classLabel(student),
                            ]
                          : [
                              student.studentId ?? student.admissionNo ?? '-',
                              _fullName(student),
                              provider.classLabel(student),
                              student.fatherName ?? '-',
                              provider.statusLabel(student),
                            ];

                      return DataTableRow(
                        isEven: index.isOdd,
                        values: values,
                        columnWidths: widths,
                        showActions: true,
                        onTap: () => _showStudentDetails(student, provider),
                        onEdit: () => _handleEdit(student),
                        onDelete: () => _handleDelete(student),
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
