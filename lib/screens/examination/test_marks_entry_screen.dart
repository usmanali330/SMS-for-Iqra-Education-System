import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class TestMarksEntryScreen extends StatefulWidget {
  const TestMarksEntryScreen({super.key});

  @override
  State<TestMarksEntryScreen> createState() => _TestMarksEntryScreenState();
}

class _TestMarksEntryScreenState extends State<TestMarksEntryScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Test Marks Entry',
            subtitle: 'Quick entry for monthly test marks',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          _buildMarksGrid(),
          const SizedBox(height: AppSpacing.xl),
          _buildSubmitAction(),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            SizedBox(
              width: isMobile ? double.infinity : 180,
              child: _buildDropdown('Monthly Test', ['May Test', 'April Test']),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 150,
              child: _buildDropdown('Class', ['10th']),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 150,
              child: _buildDropdown('Subject', ['Physics']),
            ),
            PrimaryButton(
              label: 'Load Students',
              onPressed: () {},
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) {},
      initialValue: items.first,
    );
  }

  Widget _buildMarksGrid() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - 48,
          ),
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Roll No')),
              DataColumn(label: Text('Student Name')),
              DataColumn(label: Text('Marks (Max: 20)')),
              DataColumn(label: Text('Remarks')),
            ],
            rows: List.generate(
              5,
              (index) => DataRow(
                cells: [
                  DataCell(Text('${1001 + index}')),
                  DataCell(Text('Student Name ${index + 1}')),
                  DataCell(
                    SizedBox(
                      width: 80,
                      child: TextFormField(
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    SizedBox(
                      width: 150,
                      child: TextFormField(
                        decoration: const InputDecoration(
                          hintText: 'Notes',
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitAction() {
    final bool isMobile = ResponsiveSize.isMobile(context);
    return Center(
      child: PrimaryButton(
        label: 'Submit Marks',
        onPressed: () {},
        width: isMobile ? double.infinity : null,
      ),
    );
  }
}
