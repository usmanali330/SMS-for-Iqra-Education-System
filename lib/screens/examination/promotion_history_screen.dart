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
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Student Name/Roll No',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            _buildDropdown('Current Class', ['10th', '9th']),
            const SizedBox(width: AppSpacing.md),
            PrimaryButton(label: 'Search', onPressed: () {}),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items) {
    return SizedBox(
      width: 150,
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) {},
        initialValue: items.first,
      ),
    );
  }

  Widget _buildHistoryTable() {
    return Card(
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Roll No')),
          DataColumn(label: Text('Student Name')),
          DataColumn(label: Text('Previous Class')),
          DataColumn(label: Text('New Class')),
          DataColumn(label: Text('Promotion Date')),
          DataColumn(label: Text('Status')),
        ],
        rows: [
          _buildRow(
            '1001',
            'John Doe',
            '9th',
            '10th',
            '2024-03-15',
            'Promoted',
          ),
          _buildRow(
            '1002',
            'Jane Smith',
            '9th',
            '10th',
            '2024-03-15',
            'Promoted',
          ),
        ],
      ),
    );
  }

  DataRow _buildRow(
    String roll,
    String name,
    String prev,
    String next,
    String date,
    String status,
  ) {
    return DataRow(
      cells: [
        DataCell(Text(roll)),
        DataCell(Text(name)),
        DataCell(Text(prev)),
        DataCell(Text(next)),
        DataCell(Text(date)),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: const TextStyle(color: Colors.green, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}
