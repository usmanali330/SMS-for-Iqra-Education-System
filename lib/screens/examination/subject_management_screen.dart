import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class SubjectManagementScreen extends StatefulWidget {
  const SubjectManagementScreen({super.key});

  @override
  State<SubjectManagementScreen> createState() =>
      _SubjectManagementScreenState();
}

class _SubjectManagementScreenState extends State<SubjectManagementScreen> {
  final List<Map<String, dynamic>> _subjects = [
    {
      'name': 'Mathematics',
      'code': 'MATH-101',
      'class': '10th',
      'teacher': 'Mr. Ahmed',
    },
    {
      'name': 'Physics',
      'code': 'PHY-102',
      'class': '10th',
      'teacher': 'Ms. Sara',
    },
    {
      'name': 'Chemistry',
      'code': 'CHEM-103',
      'class': '10th',
      'teacher': 'Mr. Khan',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Subject Management',
            subtitle: 'Add and manage subjects for different classes',
            actions: [
              PrimaryButton(
                label: 'Add Subject',
                onPressed: () {},
                icon: Icons.add,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSubjectsTable(),
        ],
      ),
    );
  }

  Widget _buildSubjectsTable() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - 48,
          ),
          child: Column(
            children: [
              const DataTableHeader(
                columns: ['Subject Name', 'Code', 'Assigned Class', 'Teacher'],
                columnWidths: [250, 150, 150, 200],
                showActions: true,
              ),
              ...List.generate(_subjects.length, (index) {
                final s = _subjects[index];
                return DataTableRow(
                  isEven: index % 2 != 0,
                  values: [
                    s['name'].toString(),
                    s['code'].toString(),
                    s['class'].toString(),
                    s['teacher'].toString(),
                  ],
                  columnWidths: const [250, 150, 150, 200],
                  onEdit: () {},
                  onDelete: () {},
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
