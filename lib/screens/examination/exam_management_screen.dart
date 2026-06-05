import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class ExamManagementScreen extends StatefulWidget {
  const ExamManagementScreen({super.key});

  @override
  State<ExamManagementScreen> createState() => _ExamManagementScreenState();
}

class _ExamManagementScreenState extends State<ExamManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _exams = [
    {
      'name': 'Mid Term Examination 2024',
      'type': 'Term',
      'classes': '1st to 10th',
      'startDate': '2024-05-15',
      'endDate': '2024-05-30',
      'status': 'Scheduled',
    },
    {
      'name': 'Monthly Test - April',
      'type': 'Monthly',
      'classes': 'All Classes',
      'startDate': '2024-04-20',
      'endDate': '2024-04-25',
      'status': 'Completed',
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
            title: 'Exam Management',
            subtitle: 'Setup and manage examination schedules',
            actions: [
              PrimaryButton(
                label: 'Add New Exam',
                onPressed: () => _showAddExamDialog(context),
                icon: Icons.add,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          _buildExamTable(),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 300,
              child: CustomTextField(
                controller: _searchController,
                hint: 'Search exams...',
                prefixIcon: Icons.search,
              ),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 180,
              child: CustomDropdown<String>(
                label: '',
                value: 'All',
                items: const ['All', 'Scheduled', 'In Progress', 'Completed'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
                hint: 'Status',
              ),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 180,
              child: CustomDropdown<String>(
                label: '',
                value: 'All',
                items: const ['All', 'Term', 'Monthly', 'Annual'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
                hint: 'Type',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExamTable() {
    return OverflowFix.scrollableTable(
      context: context,
      child: Container(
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
                  columns: [
                    'Exam Name',
                    'Type',
                    'Classes',
                    'Start Date',
                    'End Date',
                    'Status',
                  ],
                  columnWidths: [300, 120, 150, 120, 120, 120],
                  showActions: true,
                ),
                ...List.generate(_exams.length, (index) {
                  final exam = _exams[index];
                  return DataTableRow(
                    isEven: index % 2 != 0,
                    values: [
                      exam['name'].toString(),
                      exam['type'].toString(),
                      exam['classes'].toString(),
                      exam['startDate'].toString(),
                      exam['endDate'].toString(),
                      exam['status'].toString(),
                    ],
                    columnWidths: const [300, 120, 150, 120, 120, 120],
                    onEdit: () {},
                    onDelete: () {},
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddExamDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Exam'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  label: 'Exam Name',
                  hint: 'e.g. Mid Term 2024',
                  required: true,
                ),
                const SizedBox(height: AppSpacing.md),
                AdaptiveFormGrid(
                  children: [
                    CustomDropdown<String>(
                      label: 'Exam Type',
                      value: 'Term',
                      items: const ['Term', 'Monthly', 'Annual'],
                      itemLabelBuilder: (e) => e,
                      onChanged: (v) {},
                    ),
                    CustomTextField(
                      label: 'Classes',
                      hint: 'e.g. 1st to 10th',
                    ),
                  ],
                ),
                AdaptiveFormGrid(
                  children: [
                    CustomDatePicker(
                      label: 'Start Date',
                      selectedDate: null,
                      onDateSelected: (v) {},
                      required: true,
                    ),
                    CustomDatePicker(
                      label: 'End Date',
                      selectedDate: null,
                      onDateSelected: (v) {},
                      required: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          PrimaryButton(
            label: 'Save Exam',
            onPressed: () => Navigator.pop(context),
            width: 150,
          ),
        ],
      ),
    );
  }
}
