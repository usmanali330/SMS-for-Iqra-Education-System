import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_colors.dart';
import '../../providers/exam_provider.dart';
import '../../models/result_model.dart';
import '../../themes/app_tokens.dart';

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

    return Scaffold(
      appBar: const CustomAppBar(title: 'Result Summary'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Result Summary',
              subtitle: 'Overview and analytics of examination performance',
              showBackButton: false,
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
      ),
    );
  }

  Widget _buildExamSelector(ExamProvider provider) {
    final examsById = {
      for (final exam in provider.exams)
        if (exam.id != null) exam.id!: exam,
    };
    final exams = examsById.values.toList();
    final safeSelectedExamId = examsById.containsKey(selectedExamId)
        ? selectedExamId
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16, vertical: AppTokens.space8),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            key: ValueKey('result-summary-exam-$safeSelectedExamId-${examsById.keys.join(",")}'),
            isExpanded: true,
            hint: const Text('Select Examination'),
            value: safeSelectedExamId,
            items: exams.map((exam) {
              return DropdownMenuItem<int>(
                value: exam.id,
                child: Text(
                  '${exam.examName} (${exam.examType})',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: exams.isEmpty ? null : (value) {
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
    final total = results.length;
    final passed = results.where((r) => r.resultStatus == 'Pass').length;
    final failed = total - passed;
    final passPercentage = total > 0 ? (passed / total * 100).toStringAsFixed(1) : '0';

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 560
            ? 2
            : 1;
        final width =
            (constraints.maxWidth - (AppSpacing.md * (columns - 1))) /
            columns;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            SizedBox(
              width: width,
              child: InfoCard(
                label: 'Total Students',
                value: total.toString(),
                icon: Icons.people,
                color: AppColors.primary,
              ),
            ),
            SizedBox(
              width: width,
              child: InfoCard(
                label: 'Passed',
                value: passed.toString(),
                icon: Icons.check_circle,
                color: AppColors.success,
              ),
            ),
            SizedBox(
              width: width,
              child: InfoCard(
                label: 'Failed',
                value: failed.toString(),
                icon: Icons.cancel,
                color: AppColors.error,
              ),
            ),
            SizedBox(
              width: width,
              child: InfoCard(
                label: 'Pass %',
                value: '$passPercentage%',
                icon: Icons.trending_up,
                color: AppColors.warning,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildClassWisePerformance(List<ResultModel> results) {
    final bool isMobile = ResponsiveSize.isMobile(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTokens.space16),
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
                  minWidth: (MediaQuery.of(context).size.width - 48)
                      .clamp(760.0, double.infinity)
                      .toDouble(),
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
          padding: const EdgeInsets.all(AppTokens.space16),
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
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8, vertical: AppTokens.space4),
                    decoration: BoxDecoration(
                      color: (r.resultStatus ?? 'Pass') == 'Pass' ? AppColors.success.withValues(alpha: 0.1) : AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppTokens.radius10),
                    ),
                    child: Text(
                      r.resultStatus ?? 'N/A',
                      style: TextStyle(
                        color: (r.resultStatus ?? 'Pass') == 'Pass' ? AppColors.success : AppColors.error,
                        fontWeight: FontWeight.bold,
                        fontSize: AppTokens.font12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space12),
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
        return AppTokens.orange;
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
          style: const TextStyle(fontSize: AppTokens.font12, color: AppColors.textSecondary),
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
