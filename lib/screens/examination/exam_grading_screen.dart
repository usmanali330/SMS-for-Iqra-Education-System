import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class ExamGradingScreen extends StatefulWidget {
  const ExamGradingScreen({super.key});

  @override
  State<ExamGradingScreen> createState() => _ExamGradingScreenState();
}

class _ExamGradingScreenState extends State<ExamGradingScreen> {
  final List<Map<String, dynamic>> _grades = [
    {'grade': 'A+', 'min': 90, 'max': 100, 'point': 4.0, 'remark': 'Excellent'},
    {'grade': 'A', 'min': 80, 'max': 89, 'point': 3.7, 'remark': 'Very Good'},
    {'grade': 'B', 'min': 70, 'max': 79, 'point': 3.0, 'remark': 'Good'},
    {'grade': 'C', 'min': 60, 'max': 69, 'point': 2.0, 'remark': 'Fair'},
    {'grade': 'D', 'min': 50, 'max': 59, 'point': 1.0, 'remark': 'Poor'},
    {'grade': 'F', 'min': 0, 'max': 49, 'point': 0.0, 'remark': 'Fail'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Grading System',
            subtitle: 'Configure exam grading rules and GPAs',
            actions: [
              PrimaryButton(
                label: 'Add New Grade',
                onPressed: () {},
                icon: Icons.add,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildGradingTable(),
        ],
      ),
    );
  }

  Widget _buildGradingTable() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - 48,
          ),
          child: Column(
            children: [
              const DataTableHeader(
                columns: ['Grade', 'Min %', 'Max %', 'Grade Point', 'Remarks'],
                columnWidths: [100, 100, 100, 120, 250],
                showActions: true,
              ),
              ...List.generate(_grades.length, (index) {
                final g = _grades[index];
                return DataTableRow(
                  isEven: index % 2 != 0,
                  values: [
                    g['grade'].toString(),
                    g['min'].toString(),
                    g['max'].toString(),
                    g['point'].toString(),
                    g['remark'].toString(),
                  ],
                  columnWidths: const [100, 100, 100, 120, 250],
                  onEdit: () {},
                  onDelete: () {},
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
