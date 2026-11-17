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
    return Scaffold(
      appBar: const CustomAppBar(title: 'Promotion History'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Promotion History',
              subtitle: 'View student advancement records',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildFilters(),
            const SizedBox(height: AppSpacing.lg),
            _buildHistoryTable(),
          ],
        ),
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
                  value: null,
                  items: const [],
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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - (AppSpacing.lg * 2),
          ),
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Roll No')),
              DataColumn(label: Text('Student Name')),
              DataColumn(label: Text('Previous Class')),
              DataColumn(label: Text('New Class')),
              DataColumn(label: Text('Promotion Date')),
              DataColumn(label: Text('Status')),
            ],
            rows: const [],
          ),
        ),
      ),
    );
  }
}
