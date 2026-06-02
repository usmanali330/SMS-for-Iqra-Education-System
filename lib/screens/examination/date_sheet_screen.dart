import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class DateSheetScreen extends StatefulWidget {
  const DateSheetScreen({super.key});

  @override
  State<DateSheetScreen> createState() => _DateSheetScreenState();
}

class _DateSheetScreenState extends State<DateSheetScreen> {
  final List<Map<String, dynamic>> _schedule = [
    {
      'date': '2024-05-15',
      'day': 'Wednesday',
      'subject': 'Mathematics',
      'time': '09:00 AM - 12:00 PM',
    },
    {
      'date': '2024-05-17',
      'day': 'Friday',
      'subject': 'Physics',
      'time': '09:00 AM - 12:00 PM',
    },
    {
      'date': '2024-05-20',
      'day': 'Monday',
      'subject': 'English',
      'time': '09:00 AM - 12:00 PM',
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
            title: 'Date Sheet Management',
            subtitle: 'Generate and manage examination schedules',
            actions: [
              PrimaryButton(
                label: 'Add Entry',
                onPressed: () {},
                icon: Icons.add,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          _buildDateSheetTable(),
          const SizedBox(height: AppSpacing.xl),
          _buildActionButtons(),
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
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 250,
              child: CustomDropdown<String>(
                label: 'Examination',
                value: 'Final Term 2024',
                items: const ['Final Term 2024', 'Mid Term 2024'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 200,
              child: CustomDropdown<String>(
                label: 'Class',
                value: '10th',
                items: const ['10th', '9th', '8th'],
                itemLabelBuilder: (v) => v,
                onChanged: (v) {},
              ),
            ),
            PrimaryButton(
              label: 'View Schedule',
              onPressed: () {},
              icon: Icons.visibility_outlined,
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSheetTable() {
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
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                width:
                    150 +
                    150 +
                    250 +
                    250 +
                    80.0, // Sum of column widths + action column
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Date Sheet: Final Term Examination 2024 (Class 10th)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const DataTableHeader(
                columns: ['Date', 'Day', 'Subject', 'Time Slot'],
                columnWidths: [150, 150, 250, 250],
                showActions: true,
              ),
              ...List.generate(_schedule.length, (index) {
                final item = _schedule[index];
                return DataTableRow(
                  isEven: index % 2 != 0,
                  values: [
                    item['date'].toString(),
                    item['day'].toString(),
                    item['subject'].toString(),
                    item['time'].toString(),
                  ],
                  columnWidths: const [150, 150, 250, 250],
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

  Widget _buildActionButtons() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      alignment: WrapAlignment.center,
      children: [
        PrimaryButton(
          label: 'Print Date Sheet',
          onPressed: () {},
          icon: Icons.print,
          width: isMobile ? double.infinity : null,
        ),
        SizedBox(
          width: isMobile ? double.infinity : null,
          child: OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.share),
            label: const Text('Export to PDF'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
