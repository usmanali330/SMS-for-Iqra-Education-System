import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class PositionHoldersScreen extends StatefulWidget {
  const PositionHoldersScreen({super.key});

  @override
  State<PositionHoldersScreen> createState() => _PositionHoldersScreenState();
}

class _PositionHoldersScreenState extends State<PositionHoldersScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Position Holders',
            subtitle: 'Academic ranking and toppers analysis',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildRankingFilters(),
          const SizedBox(height: AppSpacing.xl),
          _buildToppersGrid(),
          const SizedBox(height: AppSpacing.xl),
          _buildFullRankingsTable(),
        ],
      ),
    );
  }

  Widget _buildRankingFilters() {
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
              child: _buildDropdown('Exam', ['Final Term 2024']),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 180,
              child: _buildDropdown('Class', ['10th', '9th']),
            ),
            SizedBox(
              width: isMobile
                  ? (MediaQuery.of(context).size.width - 48 - AppSpacing.md) / 2
                  : 180,
              child: _buildDropdown('Section', ['All', 'A', 'B']),
            ),
            PrimaryButton(
              label: 'Generate Rankings',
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

  Widget _buildToppersGrid() {
    final bool isMobile = ResponsiveSize.isMobile(context);

    if (isMobile) {
      return Column(
        children: [
          _buildTopperCard('1st Position', 'Jane Smith', '95.4%', Colors.amber),
          const SizedBox(height: AppSpacing.md),
          _buildTopperCard(
            '2nd Position',
            'John Doe',
            '92.1%',
            Colors.grey.shade400,
          ),
          const SizedBox(height: AppSpacing.md),
          _buildTopperCard(
            '3rd Position',
            'Alice Cooper',
            '89.8%',
            Colors.brown.shade300,
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: _buildTopperCard(
            '1st Position',
            'Jane Smith',
            '95.4%',
            Colors.amber,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildTopperCard(
            '2nd Position',
            'John Doe',
            '92.1%',
            Colors.grey.shade400,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildTopperCard(
            '3rd Position',
            'Alice Cooper',
            '89.8%',
            Colors.brown.shade300,
          ),
        ),
      ],
    );
  }

  Widget _buildTopperCard(String pos, String name, String pct, Color color) {
    return Card(
      elevation: 4,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: color, width: 4)),
        ),
        child: Column(
          children: [
            Icon(Icons.emoji_events, color: color, size: 48),
            const SizedBox(height: 8),
            Text(
              pos,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text('Marks: $pct', style: const TextStyle(color: Colors.blue)),
          ],
        ),
      ),
    );
  }

  Widget _buildFullRankingsTable() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Text(
              'Complete Class Rankings',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: MediaQuery.of(context).size.width - 48,
              ),
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Rank')),
                  DataColumn(label: Text('Roll No')),
                  DataColumn(label: Text('Student Name')),
                  DataColumn(label: Text('Total Marks')),
                  DataColumn(label: Text('Percentage')),
                  DataColumn(label: Text('Grade')),
                ],
                rows: [
                  _buildRankingRow(
                    4,
                    '1004',
                    'Bob Wilson',
                    '340/400',
                    '85.0%',
                    'A',
                  ),
                  _buildRankingRow(
                    5,
                    '1005',
                    'Sarah Connor',
                    '325/400',
                    '81.2%',
                    'A',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildRankingRow(
    int rank,
    String roll,
    String name,
    String marks,
    String pct,
    String grade,
  ) {
    return DataRow(
      cells: [
        DataCell(Text(rank.toString())),
        DataCell(Text(roll)),
        DataCell(Text(name)),
        DataCell(Text(marks)),
        DataCell(Text(pct)),
        DataCell(Text(grade)),
      ],
    );
  }
}
