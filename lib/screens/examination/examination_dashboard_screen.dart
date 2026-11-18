import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/exam_provider.dart';
import '../../providers/class_provider.dart';
import '../../models/result_model.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_tokens.dart';

class ExaminationDashboardScreen extends StatefulWidget {
  const ExaminationDashboardScreen({super.key});

  @override
  State<ExaminationDashboardScreen> createState() => _ExaminationDashboardScreenState();
}

class _ExaminationDashboardScreenState extends State<ExaminationDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final examProvider = context.read<ExamProvider>();
    await examProvider.fetchExams();
    if (examProvider.exams.isNotEmpty) {
      // Load results for the most recent exam for dashboard stats
      await examProvider.fetchResultsByExam(examProvider.exams.first.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final examProvider = context.watch<ExamProvider>();
    final classProvider = context.watch<ClassProvider>();
    final exams = examProvider.exams;
    final results = examProvider.results;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Examination Dashboard'),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ModuleHeader(
                title: 'Examination Dashboard',
                subtitle: 'Analytics, performance metrics, and exam summaries.',
              ),
              const SizedBox(height: AppSpacing.xl),
              _buildQuickStats(exams, results),
              const SizedBox(height: AppSpacing.xl),
              if (examProvider.isLoading)
                const Center(child: LoadingWidget())
              else ...[
                _buildPerformanceCharts(context, exams, results),
                const SizedBox(height: AppSpacing.xl),
                _buildClassWiseStats(context, results, classProvider),
                const SizedBox(height: AppSpacing.xl),
                _buildRecentExams(context, exams),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats(List<dynamic> exams, List<ResultModel> results) {
    final totalExams = exams.length;
    final passedCount = results.where((r) => r.resultStatus == 'Pass').length;
    final passRate = results.isNotEmpty 
        ? (passedCount / results.length * 100).toStringAsFixed(1) 
        : '0';

    return AdaptiveFormGrid(
      crossAxisCount: ResponsiveSize.isMobile(context) ? 2 : 4,
      children: [
        InfoCard(
          label: 'Total Exams',
          value: totalExams.toString(),
          icon: Icons.assignment_outlined,
          color: AppColors.primary,
        ),
        InfoCard(
          label: 'Avg. Pass Rate',
          value: '$passRate%',
          icon: Icons.trending_up,
          color: AppColors.success,
        ),
        InfoCard(
          label: 'Students Evaluated',
          value: results.length.toString(),
          icon: Icons.people_outline,
          color: AppColors.secondary,
        ),
        InfoCard(
          label: 'Pending Results',
          value: '0', // Logic to determine pending results could be added
          icon: Icons.pending_actions,
          color: AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildPerformanceCharts(BuildContext context, List<dynamic> exams, List<ResultModel> results) {
    final bool isMobile = ResponsiveSize.isMobile(context);
    
    return Column(
      children: [
        if (isMobile) ...[
          _buildSuccessRateChart(context, results),
          const SizedBox(height: AppSpacing.lg),
          _buildGradeDistributionChart(context, results),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildSuccessRateChart(context, results)),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: _buildGradeDistributionChart(context, results)),
            ],
          ),
      ],
    );
  }

  Widget _buildSuccessRateChart(BuildContext context, List<ResultModel> results) {
    final resultsByExam = <int, List<ResultModel>>{};
    for (final result in results) {
      resultsByExam.putIfAbsent(result.examId, () => []).add(result);
    }
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accentTeal,
      AppColors.accentViolet,
    ];
    final data = resultsByExam.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Exam Success Trends',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              height: 200,
              child: data.isEmpty
                  ? const Center(child: Text('No performance data available'))
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: data.indexed.map((entry) {
                        final index = entry.$1;
                        final examResults = entry.$2.value;
                        final passRate = examResults
                                .where((result) => result.resultStatus == 'Pass')
                                .length /
                            examResults.length;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: FractionallySizedBox(
                                      heightFactor: passRate,
                                      widthFactor: 0.6,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: colors[index % colors.length],
                                          borderRadius:
                                              const BorderRadius.vertical(
                                            top: Radius.circular(6),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppTokens.space8),
                                Text(
                                  'Exam ${entry.$2.key}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeDistributionChart(BuildContext context, List<ResultModel> results) {
    final grades = ['A+', 'A', 'B', 'C', 'D', 'F'];
    final Map<String, int> distribution = {};
    for (var g in grades) {
      distribution[g] = results.where((r) => r.grade == g).length;
    }
    final total = results.isEmpty ? 1 : results.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Grade Distribution',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xl),
            ...grades.map((g) {
              final count = distribution[g] ?? 0;
              final pct = count / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(g, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('$count (${(pct * 100).toStringAsFixed(0)}%)'),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space4),
                    LinearProgressIndicator(
                      value: pct,
                      backgroundColor: AppColors.borderLight,
                      valueColor: AlwaysStoppedAnimation<Color>(_getGradeColor(g)),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'A+': return AppColors.success;
      case 'A': return AppColors.success.withValues(alpha: 0.8);
      case 'B': return AppColors.primary;
      case 'C': return AppColors.warning;
      case 'D': return AppTokens.orange;
      case 'F': return AppColors.error;
      default: return AppColors.textMuted;
    }
  }

  Widget _buildClassWiseStats(BuildContext context, List<ResultModel> results, ClassProvider classProvider) {
    final resultsByClass = <int, List<ResultModel>>{};
    for (final result in results) {
      final classId = result.classId;
      if (classId != null) {
        resultsByClass.putIfAbsent(classId, () => []).add(result);
      }
    }
    final classesById = {
      for (final classModel in classProvider.classes)
        if (classModel.id != null) classModel.id!: classModel,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Class-wise Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.lg),
            const DataTableHeader(
              columns: ['Class Name', 'Total Students', 'Pass Rate', 'Top Grade'],
              columnWidths: [200, 150, 150, 150],
            ),
            if (resultsByClass.isEmpty)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: Text('No performance data available')),
              )
            else
              ...resultsByClass.entries.map((entry) {
                final classResults = entry.value;
                final passRate = classResults
                        .where((result) => result.resultStatus == 'Pass')
                        .length /
                    classResults.length *
                    100;
                final gradeCounts = <String, int>{};
                for (final result in classResults) {
                  final grade = result.grade;
                  if (grade != null && grade.isNotEmpty) {
                    gradeCounts.update(
                      grade,
                      (count) => count + 1,
                      ifAbsent: () => 1,
                    );
                  }
                }
                final topGrade = gradeCounts.entries.isEmpty
                    ? '-'
                    : (gradeCounts.entries.toList()
                          ..sort((a, b) => b.value.compareTo(a.value)))
                        .first
                        .key;
                final classModel = classesById[entry.key];
                final classLabel = classModel == null
                    ? 'Class ${entry.key}'
                    : classProvider.classLabel(classModel);
                return DataTableRow(
                  values: [
                    classLabel,
                    '${classResults.length}',
                    '${passRate.toStringAsFixed(1)}%',
                    topGrade,
                  ],
                  columnWidths: const [200, 150, 150, 150],
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentExams(BuildContext context, List<dynamic> exams) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              'Recent Examinations',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          ...exams.take(5).map((e) => ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.assignment, color: AppColors.primary, size: 20),
            ),
            title: Text(e.examName, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${e.examType} • ${e.startDate}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/examination/examinations'),
          )),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}
