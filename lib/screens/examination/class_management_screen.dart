import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class ClassManagementScreen extends StatefulWidget {
  const ClassManagementScreen({super.key});

  @override
  State<ClassManagementScreen> createState() => _ClassManagementScreenState();
}

class _ClassManagementScreenState extends State<ClassManagementScreen> {
  final List<Map<String, dynamic>> _classes = [
    {'name': '10th', 'section': 'A', 'teacher': 'Mr. Ali', 'students': 45},
    {'name': '10th', 'section': 'B', 'teacher': 'Ms. Zara', 'students': 42},
    {'name': '9th', 'section': 'A', 'teacher': 'Mr. Usman', 'students': 38},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Class Management'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ModuleHeader(
              title: 'Class Management',
              subtitle: 'Configure classes, sections, and class teachers',
              showBackButton: false,
              actions: [
                PrimaryButton(
                  label: 'Add Class',
                  onPressed: () {},
                  icon: Icons.add,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildClassesTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildClassesTable() {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Class Name')),
            DataColumn(label: Text('Section')),
            DataColumn(label: Text('Class Teacher')),
            DataColumn(label: Text('Total Students')),
            DataColumn(label: Text('Actions')),
          ],
          rows: _classes.map((c) {
            return DataRow(
              cells: [
                DataCell(Text(c['name'].toString())),
                DataCell(Text(c['section'].toString())),
                DataCell(Text(c['teacher'].toString())),
                DataCell(Text(c['students'].toString())),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () {},
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          size: 20,
                          color: AppTokens.error,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
