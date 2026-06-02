import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class BlankAwardListScreen extends StatefulWidget {
  const BlankAwardListScreen({super.key});

  @override
  State<BlankAwardListScreen> createState() => _BlankAwardListScreenState();
}

class _BlankAwardListScreenState extends State<BlankAwardListScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Blank Award List',
            subtitle: 'Generate manual marks entry sheets for teachers',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSelectionCriteria(),
          const SizedBox(height: AppSpacing.lg),
          _buildPreviewSheet(),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: PrimaryButton(
              label: 'Generate & Print PDF',
              onPressed: () {},
              icon: Icons.print,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionCriteria() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            _buildDropdown('Exam', [
              'Final Term 2024',
            ], isMobile ? double.infinity : 160),
            _buildDropdown(
              'Class',
              ['10th'],
              isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 160,
            ),
            _buildDropdown(
              'Section',
              ['A'],
              isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 160,
            ),
            _buildDropdown('Subject', [
              'Mathematics',
            ], isMobile ? double.infinity : 160),
            PrimaryButton(
              label: 'Preview Sheet',
              onPressed: () {},
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, double width) {
    return SizedBox(
      width: width,
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) {},
        initialValue: items.first,
      ),
    );
  }

  Widget _buildPreviewSheet() {
    return Card(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            width: double.infinity,
            color: Colors.grey.shade100,
            child: const Column(
              children: [
                Text(
                  'BLANK AWARD LIST',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text('Subject: Mathematics | Class: 10th-A | Session: 2023-24'),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Roll No')),
                DataColumn(label: Text('Student Name')),
                DataColumn(label: Text('Obtained Marks')),
                DataColumn(label: Text('Marks in Words')),
                DataColumn(label: Text('Remarks')),
              ],
              rows: List.generate(
                5,
                (index) => DataRow(
                  cells: [
                    DataCell(Text('${1001 + index}')),
                    DataCell(Text('Student Name ${index + 1}')),
                    const DataCell(Text('__________')),
                    const DataCell(Text('____________________')),
                    const DataCell(Text('__________')),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.lg,
              alignment: WrapAlignment.spaceBetween,
              children: const [
                Text('Teacher Signature: ________________'),
                Text('Examiner Signature: ________________'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
