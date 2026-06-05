import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class PromotionHistoryScreen extends StatefulWidget {
  const PromotionHistoryScreen({super.key});

  @override
  State<PromotionHistoryScreen> createState() => _PromotionHistoryScreenState();
}

class _PromotionHistoryScreenState extends State<PromotionHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Promotion History',
            subtitle: 'View student advancement records',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          _buildHistoryTable(),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            AdaptiveFormGrid(
              children: [
                const CustomTextField(
                  label: 'Student Name/Roll No',
                  hint: 'Search...',
                  prefixIcon: Icons.search,
                ),
                CustomDropdown<String>(
                  label: 'Current Class',
                  value: '10th',
                  items: const ['10th', '9th'],
                  itemLabelBuilder: (v) => v,
                  onChanged: (v) {},
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Search History',
              onPressed: () {},
              icon: Icons.search,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTable() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: OverflowFix.scrollableTable(
        child: Column(
          children: [
            const DataTableHeader(
              columns: [
                'Roll No',
                'Student Name',
                'Previous Class',
                'New Class',
                'Promotion Date',
                'Status',
              ],
              columnWidths: [100, 200, 150, 150, 150, 120],
            ),
            ...List.generate(2, (index) {
              final isEven = index % 2 != 0;
              return DataTableRow(
                isEven: isEven,
                values: index == 0 
                  ? ['1001', 'John Doe', '9th', '10th', '2024-03-15', 'Promoted']
                  : ['1002', 'Jane Smith', '9th', '10th', '2024-03-15', 'Promoted'],
                columnWidths: const [100, 200, 150, 150, 150, 120],
              );
            }),
          ],
        ),
      ),
    );
  }
}
