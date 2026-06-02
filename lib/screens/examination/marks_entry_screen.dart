import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class MarksEntryScreen extends StatefulWidget {
  const MarksEntryScreen({super.key});

  @override
  State<MarksEntryScreen> createState() => _MarksEntryScreenState();
}

class _MarksEntryScreenState extends State<MarksEntryScreen> {
  final List<Map<String, dynamic>> _students = [
    {
      'id': '101',
      'name': 'John Doe',
      'rollNo': '1',
      'obtained': 85,
      'total': 100,
    },
    {
      'id': '102',
      'name': 'Jane Smith',
      'rollNo': '2',
      'obtained': 92,
      'total': 100,
    },
    {
      'id': '103',
      'name': 'Bob Wilson',
      'rollNo': '3',
      'obtained': 78,
      'total': 100,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Marks Entry',
            subtitle: 'Enter and manage student examination marks',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSelectionFilters(),
          const SizedBox(height: AppSpacing.lg),
          _buildMarksTable(),
          const SizedBox(height: AppSpacing.xl),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      alignment: WrapAlignment.end,
      children: [
        SizedBox(
          width: isMobile ? double.infinity : null,
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Reset'),
          ),
        ),
        PrimaryButton(
          label: 'Save Marks',
          onPressed: () {},
          width: isMobile ? double.infinity : null,
        ),
      ],
    );
  }

  Widget _buildSelectionFilters() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 200,
              child: CustomDropdown<String>(
                label: 'Exam',
                value: 'Final Term 2024',
                items: const ['Final Term 2024', 'Mid Term 2024'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width - 64 - AppSpacing.md) / 2
                  : 150,
              child: CustomDropdown<String>(
                label: 'Class',
                value: '10th',
                items: const ['10th', '9th', '8th'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width - 64 - AppSpacing.md) / 2
                  : 120,
              child: CustomDropdown<String>(
                label: 'Section',
                value: 'A',
                items: const ['A', 'B', 'C'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 200,
              child: CustomDropdown<String>(
                label: 'Subject',
                value: 'Mathematics',
                items: const ['Mathematics', 'Physics', 'Chemistry'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            PrimaryButton(
              label: 'Filter',
              onPressed: () {},
              icon: Icons.filter_alt_outlined,
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarksTable() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  'Student Marks List',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Total Marks: 100',
                    style: TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width - 48,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DataTableHeader(
                    columns: const [
                      'Roll No',
                      'Student Name',
                      'Obtained Marks',
                      'Total Marks',
                      'Grade',
                      'Remarks',
                    ],
                    columnWidths: const [100, 250, 150, 120, 100, 250],
                  ),
                  ...List.generate(_students.length, (index) {
                    final student = _students[index];
                    return DataTableRow(
                      isEven: index % 2 != 0,
                      values: [
                        student['rollNo'],
                        student['name'],
                        student['obtained'].toString(),
                        student['total'].toString(),
                        _calculateGrade(student['obtained'] as int),
                        'Excellent', // Placeholder for remarks
                      ],
                      columnWidths: const [100, 250, 150, 120, 100, 250],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _calculateGrade(int marks) {
    if (marks >= 90) return 'A+';
    if (marks >= 80) return 'A';
    if (marks >= 70) return 'B';
    if (marks >= 60) return 'C';
    return 'F';
  }
}
