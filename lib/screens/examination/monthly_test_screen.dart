import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class MonthlyTestScreen extends StatefulWidget {
  const MonthlyTestScreen({super.key});

  @override
  State<MonthlyTestScreen> createState() => _MonthlyTestScreenState();
}

class _MonthlyTestScreenState extends State<MonthlyTestScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Monthly Test Management',
            subtitle: 'Schedule and manage periodic assessments',
            actions: [
              PrimaryButton(
                label: 'New Test',
                onPressed: () {},
                icon: Icons.add,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildTestList(),
        ],
      ),
    );
  }

  Widget _buildTestList() {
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
                columns: ['Test Name', 'Subject', 'Class', 'Date', 'Status'],
                columnWidths: [200, 200, 100, 150, 150],
                showActions: true,
              ),
              DataTableRow(
                values: const [
                  'April Test',
                  'Mathematics',
                  '10th',
                  '2024-04-20',
                  'Completed',
                ],
                columnWidths: const [200, 200, 100, 150, 150],
                onEdit: () {},
                onDelete: () {},
              ),
              DataTableRow(
                isEven: true,
                values: const [
                  'May Test',
                  'Physics',
                  '10th',
                  '2024-05-22',
                  'Scheduled',
                ],
                columnWidths: const [200, 200, 100, 150, 150],
                onEdit: () {},
                onDelete: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }
}
