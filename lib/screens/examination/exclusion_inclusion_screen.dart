import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class ExclusionInclusionScreen extends StatefulWidget {
  final bool isExclusion;
  const ExclusionInclusionScreen({super.key, required this.isExclusion});

  @override
  State<ExclusionInclusionScreen> createState() =>
      _ExclusionInclusionScreenState();
}

class _ExclusionInclusionScreenState extends State<ExclusionInclusionScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: widget.isExclusion ? 'Exclude Students' : 'Include Students',
            subtitle: widget.isExclusion
                ? 'Remove students from examination eligibility'
                : 'Add students back to examination list',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          _buildStudentTable(),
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
                  labelText: 'Search Student',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            _buildDropdown('Class', ['10th', '9th']),
            const SizedBox(width: AppSpacing.md),
            PrimaryButton(label: 'Fetch List', onPressed: () {}),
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

  Widget _buildStudentTable() {
    return Card(
      child: DataTable(
        columns: [
          const DataColumn(label: Text('Roll No')),
          const DataColumn(label: Text('Student Name')),
          const DataColumn(label: Text('Current Status')),
          DataColumn(label: Text(widget.isExclusion ? 'Reason' : 'Action')),
          const DataColumn(label: Text('Action')),
        ],
        rows: [
          _buildRow('1001', 'John Doe', 'Active'),
          _buildRow('1002', 'Jane Smith', 'Active'),
        ],
      ),
    );
  }

  DataRow _buildRow(String roll, String name, String status) {
    return DataRow(
      cells: [
        DataCell(Text(roll)),
        DataCell(Text(name)),
        DataCell(Text(status)),
        DataCell(
          widget.isExclusion
              ? TextFormField(
                  decoration: const InputDecoration(
                    hintText: 'e.g. Dues pending',
                  ),
                )
              : const Text('-'),
        ),
        DataCell(
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.isExclusion ? Colors.red : Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text(widget.isExclusion ? 'Exclude' : 'Include'),
          ),
        ),
      ],
    );
  }
}
