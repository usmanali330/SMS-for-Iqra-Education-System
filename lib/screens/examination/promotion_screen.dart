import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class PromotionScreen extends StatefulWidget {
  const PromotionScreen({super.key});

  @override
  State<PromotionScreen> createState() => _PromotionScreenState();
}

class _PromotionScreenState extends State<PromotionScreen> {
  final List<Map<String, dynamic>> _students = [
    {
      'name': 'John Doe',
      'rollNo': '1',
      'currentClass': '9th',
      'result': 'Pass',
      'selected': true,
    },
    {
      'name': 'Jane Smith',
      'rollNo': '2',
      'currentClass': '9th',
      'result': 'Pass',
      'selected': true,
    },
    {
      'name': 'Bob Wilson',
      'rollNo': '3',
      'currentClass': '9th',
      'result': 'Fail',
      'selected': false,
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
            title: 'Student Promotion',
            subtitle: 'Promote students to next academic level',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSelectionCriteria(),
          const SizedBox(height: AppSpacing.lg),
          _buildStudentList(),
          const SizedBox(height: AppSpacing.xl),
          _buildPromotionAction(),
        ],
      ),
    );
  }

  Widget _buildSelectionCriteria() {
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
              width: isMobile
                  ? (MediaQuery.of(context).size.width -
                            48 -
                            AppSpacing.md -
                            32) /
                        2
                  : 200,
              child: CustomDropdown<String>(
                label: 'From Class',
                value: '9th',
                items: const ['9th', '8th'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Icon(
                Icons.arrow_forward_rounded,
                color: AppTheme.secondaryGray,
              ),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width -
                            48 -
                            AppSpacing.md -
                            32) /
                        2
                  : 200,
              child: CustomDropdown<String>(
                label: 'To Class',
                value: '10th',
                items: const ['10th', '9th'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            PrimaryButton(
              label: 'Fetch Students',
              onPressed: () {},
              icon: Icons.download_rounded,
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentList() {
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
            child: Text(
              'Eligible Students',
              style: Theme.of(context).textTheme.titleLarge,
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
                  const DataTableHeader(
                    columns: [
                      'Select',
                      'Roll No',
                      'Student Name',
                      'Result',
                      'Status',
                    ],
                    columnWidths: [80, 100, 250, 150, 150],
                  ),
                  ...List.generate(_students.length, (index) {
                    final student = _students[index];
                    return DataTableRow(
                      isEven: index % 2 != 0,
                      values: [
                        '✓', // Checkbox placeholder
                        student['rollNo'].toString(),
                        student['name'].toString(),
                        student['result'].toString(),
                        student['selected'] ? 'Promoting' : 'Holding',
                      ],
                      columnWidths: const [80, 100, 250, 150, 150],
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

  Widget _buildPromotionAction() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppTheme.primaryBlue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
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
                    fontSize: 13,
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
                label: 'Bulk Promote (2 Students)',
                onPressed: () => _showConfirmation(),
                width: isMobile ? MediaQuery.of(context).size.width - 64 : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Promotion'),
        content: const Text(
          'Are you sure you want to promote the selected students to Class 10th?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Promote'),
          ),
        ],
      ),
    );
  }
}
