import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class AssociateSubjectScreen extends StatefulWidget {
  const AssociateSubjectScreen({super.key});

  @override
  State<AssociateSubjectScreen> createState() => _AssociateSubjectScreenState();
}

class _AssociateSubjectScreenState extends State<AssociateSubjectScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Associate Subjects',
            subtitle: 'Map subjects to classes and assign teachers',
            actions: [
              PrimaryButton(
                label: 'Add Mapping',
                onPressed: () {},
                icon: Icons.link,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildMappingTable(),
        ],
      ),
    );
  }

  Widget _buildMappingTable() {
    return Card(
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Class')),
          DataColumn(label: Text('Section')),
          DataColumn(label: Text('Subject')),
          DataColumn(label: Text('Assigned Teacher')),
          DataColumn(label: Text('Actions')),
        ],
        rows: [
          _buildRow('10th', 'A', 'Mathematics', 'Mr. Ahmed'),
          _buildRow('10th', 'A', 'Physics', 'Ms. Sara'),
          _buildRow('9th', 'B', 'English', 'Mr. Usman'),
        ],
      ),
    );
  }

  DataRow _buildRow(String cls, String sec, String sub, String teacher) {
    return DataRow(
      cells: [
        DataCell(Text(cls)),
        DataCell(Text(sec)),
        DataCell(Text(sub)),
        DataCell(Text(teacher)),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, size: 20),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}
