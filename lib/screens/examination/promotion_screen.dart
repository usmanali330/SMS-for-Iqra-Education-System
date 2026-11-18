import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/promotion_model.dart';
import '../../models/class_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/student_provider.dart';
import '../../providers/promotion_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_tokens.dart';

class PromotionScreen extends StatefulWidget {
  const PromotionScreen({super.key});

  @override
  State<PromotionScreen> createState() => _PromotionScreenState();
}

class _PromotionScreenState extends State<PromotionScreen> {
  int? _fromClassId;
  int? _toClassId;
  final Set<int> _selectedStudentIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClassProvider>().fetchClasses(refresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final classProvider = context.watch<ClassProvider>();
    final studentProvider = context.watch<StudentProvider>();
    final promotionProvider = context.watch<PromotionProvider>();

    return Scaffold(
      appBar: const CustomAppBar(title: 'Student Promotion'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Student Promotion',
              subtitle: 'Promote students to next academic level',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildSelectionCriteria(classProvider),
            const SizedBox(height: AppSpacing.lg),
            if (studentProvider.isLoading || promotionProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_fromClassId != null && studentProvider.students.isNotEmpty)
              _buildStudentList(studentProvider)
            else if (_fromClassId != null)
              const EmptyState(
                icon: Icons.people_outline,
                title: 'No Students Found',
                message: 'No students are enrolled in the selected class.',
              ),
            const SizedBox(height: AppSpacing.xl),
            if (_selectedStudentIds.isNotEmpty && _toClassId != null)
              _buildPromotionAction(classProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionCriteria(ClassProvider classProvider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Classes',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            AdaptiveFormGrid(
              children: [
                CustomDropdown<int?>(
                  label: 'From Class',
                  value: _fromClassId,
                  items: classProvider.classes.map((c) => c.id).toList(),
                  itemLabelBuilder: (id) {
                    final c = classProvider.classes.firstWhere((c) => c.id == id);
                    return '${c.className} - ${c.section}';
                  },
                  onChanged: (v) {
                    setState(() {
                      _fromClassId = v;
                      _selectedStudentIds.clear();
                    });
                  },
                ),
                CustomDropdown<int?>(
                  label: 'To Class',
                  value: _toClassId,
                  items: classProvider.classes.map((c) => c.id).toList(),
                  itemLabelBuilder: (id) {
                    final c = classProvider.classes.firstWhere((c) => c.id == id);
                    return '${c.className} - ${c.section}';
                  },
                  onChanged: (v) => setState(() => _toClassId = v),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Fetch Students',
              onPressed: () {
                if (_fromClassId != null) {
                  context.read<StudentProvider>().fetchStudentsByClass(_fromClassId!);
                }
              },
              icon: Icons.download_rounded,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentList(StudentProvider studentProvider) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTokens.space16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Eligible Students',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedStudentIds.length == studentProvider.students.length) {
                        _selectedStudentIds.clear();
                      } else {
                        _selectedStudentIds.addAll(studentProvider.students.map((s) => s.id!));
                      }
                    });
                  },
                  child: Text(_selectedStudentIds.length == studentProvider.students.length
                      ? 'Deselect All'
                      : 'Select All'),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width - (AppSpacing.lg * 2),
              ),
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Select')),
                  DataColumn(label: Text('Roll No')),
                  DataColumn(label: Text('Student Name')),
                  DataColumn(label: Text('Father Name')),
                ],
                rows: studentProvider.students.map((student) {
                  final isSelected = _selectedStudentIds.contains(student.id);
                  return DataRow(
                    selected: isSelected,
                    onSelectChanged: (v) {
                      setState(() {
                        if (v == true) {
                          _selectedStudentIds.add(student.id!);
                        } else {
                          _selectedStudentIds.remove(student.id!);
                        }
                      });
                    },
                    cells: [
                      DataCell(Checkbox(
                        value: isSelected,
                        onChanged: (v) {
                          setState(() {
                            if (v == true) {
                              _selectedStudentIds.add(student.id!);
                            } else {
                              _selectedStudentIds.remove(student.id!);
                            }
                          });
                        },
                      )),
                      DataCell(Text(student.rollNo ?? '-')),
                      DataCell(Text('${student.firstName} ${student.lastName}')),
                      DataCell(Text(student.fatherName ?? '-')),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionAction(ClassProvider classProvider) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final toClass = classProvider.classes.firstWhere((c) => c.id == _toClassId);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: AppTheme.primaryBlue),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: Text(
                  'Careful: Promoting students will update their current class and academic records. This action cannot be easily undone.',
                  style: TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w500,
                    fontSize: AppTokens.font13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: isMobile
                ? MainAxisAlignment.center
                : MainAxisAlignment.end,
            children: [
              PrimaryButton(
                label: 'Bulk Promote (${_selectedStudentIds.length} Students)',
                onPressed: _fromClassId == _toClassId
                    ? null
                    : () => _showConfirmation(toClass),
                width: isMobile ? double.infinity : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showConfirmation(ClassModel toClass) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Promotion'),
        content: Text(
          'Are you sure you want to promote the selected students to ${toClass.className} - ${toClass.section}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _executePromotion();
            },
            child: const Text('Promote'),
          ),
        ],
      ),
    );
  }

  void _executePromotion() async {
    final studentProvider = context.read<StudentProvider>();
    final promotionProvider = context.read<PromotionProvider>();

    int successCount = 0;
    for (int studentId in _selectedStudentIds) {
      final promotion = PromotionModel(
        studentId: studentId,
        oldClass: _className(_fromClassId),
        newClass: _className(_toClassId),
        oldClassId: _fromClassId,
        newClassId: _toClassId,
        promotedDate: DateTime.now().toString(),
        promotedBy: 'Admin',
      );

      final success = await promotionProvider.promoteStudent(promotion);
      if (success) {
        successCount++;
      }
    }

    if (mounted) {
      await studentProvider.fetchStudents(refresh: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully promoted $successCount students')),
      );
      setState(() {
        _selectedStudentIds.clear();
      });
      await studentProvider.fetchStudentsByClass(_fromClassId!);
    }
  }

  String _className(int? id) {
    if (id == null) return '-';
    final classes = context.read<ClassProvider>().classes;
    final matches = classes.where((item) => item.id == id);
    if (matches.isEmpty) return 'Class $id';
    final item = matches.first;
    return item.section?.isNotEmpty == true
        ? '${item.className} - ${item.section}'
        : item.className;
  }
}
