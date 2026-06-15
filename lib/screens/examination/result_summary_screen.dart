import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_colors.dart';
import '../../providers/exam_provider.dart';
import '../../models/result_model.dart';

class ResultSummaryScreen extends StatefulWidget {
  const ResultSummaryScreen({super.key});

  @override
  State<ResultSummaryScreen> createState() => _ResultSummaryScreenState();
}

class _ResultSummaryScreenState extends State<ResultSummaryScreen> {
  int? selectedExamId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
    });
  }

  @override
  Widget build(BuildContext context) {
    final examProvider = context.watch<ExamProvider>();
    final results = examProvider.results;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Result Summary',
            subtitle: 'Overview and analytics of examination performance',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildExamSelector(examProvider),
          const SizedBox(height: AppSpacing.xl),
          if (examProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (selectedExamId == null)
            const EmptyState(
              icon: Icons.assignment_outlined,
              title: 'No Exam Selected',
              message: 'Please select an examination to view the results summary.',
            )
          else if (results.isEmpty)
            const EmptyState(
              icon: Icons.analytics_outlined,
              title: 'No Data Available',
              message: 'No results found for the selected examination.',
            )
          else ...[
            _buildSummaryStats(results),
            const SizedBox(height: AppSpacing.xl),
            _buildClassWisePerformance(results),
          ],
        ],
      ),
    );
  }

  Widget _buildExamSelector(ExamProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            isExpanded: true,
            hint: const Text('Select Examination'),
            value: selectedExamId,
            items: provider.exams.map((exam) {
              return DropdownMenuItem<int>(
                value: exam.id,
                child: Text('${exam.examName} (${exam.examType})'),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedExamId = value;
              });
              if (value != null) {
                provider.fetchResultsByExam(value);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryStats(List<ResultModel> results) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    final total = results.length;
    final passed = results.where((r) => r.resultStatus == 'Pass').length;
    final failed = total - passed;
    final passPercentage = total > 0 ? (passed / total * 100).toStringAsFixed(1) : '0';

    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  label: 'Total Students',
                  value: total.toString(),
                  icon: Icons.people,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  label: 'Passed',
                  value: passed.toString(),
                  icon: Icons.check_circle,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: InfoCard(
                  label: 'Failed',
                  value: failed.toString(),
                  icon: Icons.cancel,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InfoCard(
                  label: 'Pass %',
                  value: '$passPercentage%',
                  icon: Icons.trending_up,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: InfoCard(
            label: 'Total Students',
            value: total.toString(),
            icon: Icons.people,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Passed',
            value: passed.toString(),
            icon: Icons.check_circle,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Failed',
            value: failed.toString(),
            icon: Icons.cancel,
            color: AppColors.error,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: InfoCard(
            label: 'Pass %',
            value: '$passPercentage%',
            icon: Icons.trending_up,
            color: AppColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _buildClassWisePerformance(List<ResultModel> results) {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Detailed Student Performance',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (isMobile)
            _buildMobileListView(results)
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: MediaQuery.of(context).size.width - 48,
                ),
                child: _buildDesktopTable(results),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(List<ResultModel> results) {
    return Column(
      children: [
        const DataTableHeader(
          columns: [
            'Rank',
            'Obtained',
            'Total',
            'Percentage',
            'Grade',
            'Status',
          ],
          columnWidths: [80, 150, 100, 100, 100, 120],
        ),
        ...results.asMap().entries.map((entry) {
          final i = entry.key;
          final r = entry.value;
          return DataTableRow(
            isEven: i.isEven,
            values: [
              '#${r.rank}',
              '${r.totalObtained}',
              '${r.totalMarks}',
              '${r.percentage.toStringAsFixed(1)}%',
              r.grade ?? 'N/A',
              r.resultStatus ?? 'N/A',
            ],
            columnWidths: [80, 150, 100, 100, 100, 120],
          );
        }),
      ],
    );
  }

  Widget _buildMobileListView(List<ResultModel> results) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: results.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final r = results[index];
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rank #${r.rank}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (r.resultStatus ?? 'Pass') == 'Pass' ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      r.resultStatus ?? 'N/A',
                      style: TextStyle(
                        color: (r.resultStatus ?? 'Pass') == 'Pass' ? AppColors.success : AppColors.error,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatItem('Obtained', '${r.totalObtained}/${r.totalMarks}'),
                  _buildStatItem('Percentage', '${r.percentage.toStringAsFixed(1)}%'),
                  _buildStatItem('Grade', r.grade ?? 'N/A', color: _getGradeColor(r.grade ?? 'N/A')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A+':
      case 'A':
        return AppColors.success;
      case 'B':
      case 'C':
        return AppColors.warning;
      case 'D':
        return Colors.orange;
      case 'F':
        return AppColors.error;
      default:
        return AppColors.textPrimary;
    }
  }

  Widget _buildStatItem(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}


