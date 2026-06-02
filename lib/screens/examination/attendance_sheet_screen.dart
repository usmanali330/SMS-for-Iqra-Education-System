import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class ExamAttendanceSheetScreen extends StatefulWidget {
  const ExamAttendanceSheetScreen({super.key});

  @override
  State<ExamAttendanceSheetScreen> createState() =>
      _ExamAttendanceSheetScreenState();
}

class _ExamAttendanceSheetScreenState extends State<ExamAttendanceSheetScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Exam Attendance',
            subtitle: 'Generate and mark student presence during exams',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildSelectionBar(),
          const SizedBox(height: AppSpacing.lg),
          _buildAttendanceTable(),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: PrimaryButton(
              label: 'Download Sheet (PDF)',
              onPressed: () {},
              icon: Icons.download,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionBar() {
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
              'Subject',
              ['Mathematics'],
              isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 160,
            ),
            _buildDropdown(
              'Date',
              ['2024-05-15'],
              isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 160,
            ),
            _buildDropdown('Class', ['10th'], isMobile ? double.infinity : 160),
            PrimaryButton(
              label: 'Fetch List',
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
        ),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (v) {},
        initialValue: items.first,
      ),
    );
  }

  Widget _buildAttendanceTable() {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Attendance Sheet - Mathematics',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                const Text(
                  'Date: 2024-05-15',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Roll No')),
                DataColumn(label: Text('Student Name')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Answer Sheet No')),
                DataColumn(label: Text('Signature')),
              ],
              rows: [
                _buildRow('1001', 'John Doe'),
                _buildRow('1002', 'Jane Smith'),
                _buildRow('1003', 'Bob Wilson'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildRow(String roll, String name) {
    return DataRow(
      cells: [
        DataCell(Text(roll)),
        DataCell(Text(name)),
        DataCell(
          SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 1, label: Text('P')),
              ButtonSegment(value: 0, label: Text('A')),
            ],
            selected: const {1},
            showSelectedIcon: false,
            onSelectionChanged: (_) {},
          ),
        ),
        DataCell(
          SizedBox(
            width: 100,
            child: TextFormField(
              decoration: const InputDecoration(hintText: 'e.g. 54321'),
            ),
          ),
        ),
        DataCell(
          Container(
            width: 80,
            height: 30,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }
}
