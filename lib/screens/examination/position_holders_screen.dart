import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/exam_provider.dart';
import '../../providers/student_provider.dart';
import '../../models/result_model.dart';
import '../../models/exam_model.dart';
import '../../models/class_model.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_colors.dart';
import '../../themes/app_theme.dart';
import '../../themes/app_tokens.dart';

class PositionHoldersScreen extends StatefulWidget {
  const PositionHoldersScreen({super.key});

  @override
  State<PositionHoldersScreen> createState() => _PositionHoldersScreenState();
}

class _PositionHoldersScreenState extends State<PositionHoldersScreen> {
  int? _selectedExamId;
  int? _selectedClassId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamProvider>().fetchExams();
      context.read<ClassProvider>().fetchClasses();
      context.read<StudentProvider>().fetchStudents();
    });
  }

  void _onGenerateRankings() {
    if (_selectedExamId != null) {
      context.read<ExamProvider>().fetchResultsByExam(_selectedExamId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final examProvider = context.watch<ExamProvider>();
    final classProvider = context.watch<ClassProvider>();
    final studentProvider = context.watch<StudentProvider>();

    List<ResultModel> filteredResults = examProvider.results;
    if (_selectedClassId != null) {
      filteredResults = filteredResults.where((r) {
        final student = studentProvider.students.where((s) => s.id == r.studentId).firstOrNull;
        return student?.classId == _selectedClassId;
      }).toList();
    }
    
    // Sort by rank
    filteredResults.sort((a, b) => (a.rank ?? 999).compareTo(b.rank ?? 999));

    final top3 = filteredResults.take(3).toList();

    return Scaffold(
      appBar: const CustomAppBar(title: 'Position Holders'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Position Holders',
              subtitle: 'Academic ranking and toppers analysis',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildRankingFilters(examProvider.exams, classProvider.classes),
            const SizedBox(height: AppSpacing.xl),
            if (examProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_selectedExamId == null)
              const EmptyState(
                icon: Icons.filter_list,
                title: 'Select Exam',
                message: 'Select an exam and class to view position holders',
              )
            else if (filteredResults.isEmpty)
              const EmptyState(
                icon: Icons.emoji_events_outlined,
                title: 'No Data',
                message: 'No results calculated for this selection yet.',
              )
            else ...[
              _buildToppersGrid(top3, studentProvider),
              const SizedBox(height: AppSpacing.xl),
              _buildFullRankingsTable(filteredResults, studentProvider),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRankingFilters(List<ExamModel> exams, List<ClassModel> classes) {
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
              width: isMobile ? double.infinity : 200,
              child: CustomDropdown<int?>(
                label: 'Exam',
                value: _selectedExamId,
                items: exams.map((e) => e.id).toList(),
                itemLabelBuilder: (id) => exams.firstWhere((e) => e.id == id).examName,
                onChanged: (v) => setState(() => _selectedExamId = v),
              ),
            ),
            SizedBox(
              width: isMobile ? double.infinity : 200,
              child: CustomDropdown<int?>(
                label: 'Class',
                value: _selectedClassId,
                items: classes.map((c) => c.id).toList(),
                itemLabelBuilder: (id) {
                  final cls = classes.firstWhere((c) => c.id == id);
                  return '${cls.className}${cls.section != null ? " (${cls.section})" : ""}';
                },
                onChanged: (v) => setState(() => _selectedClassId = v),
              ),
            ),
            PrimaryButton(
              label: 'View Rankings',
              onPressed: _onGenerateRankings,
              width: isMobile ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToppersGrid(List<ResultModel> toppers, StudentProvider studentProvider) {
    final bool isMobile = ResponsiveSize.isMobile(context);

    if (toppers.isEmpty) return const SizedBox();

    final widgets = <Widget>[];
    
    if (toppers.length > 1) {
      // 2nd Place
      widgets.add(_buildTopperCard(
        '2nd Position',
        studentProvider.fullNameById(toppers[1].studentId),
        '${toppers[1].percentage.toStringAsFixed(1)}%',
        AppTokens.border,
      ));
    }
    
    // 1st Place
    widgets.add(_buildTopperCard(
      '1st Position',
      studentProvider.fullNameById(toppers[0].studentId),
      '${toppers[0].percentage.toStringAsFixed(1)}%',
      AppTokens.warning,
      isWinner: true,
    ));

    if (toppers.length > 2) {
      // 3rd Place
      widgets.add(_buildTopperCard(
        '3rd Position',
        studentProvider.fullNameById(toppers[2].studentId),
        '${toppers[2].percentage.toStringAsFixed(1)}%',
        AppTokens.text,
      ));
    }

    if (isMobile) {
      return Column(children: widgets.map((w) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: w,
      )).toList());
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: widgets.map((w) => Expanded(child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space4),
        child: w,
      ))).toList(),
    );
  }

  Widget _buildTopperCard(String pos, String name, String pct, Color color, {bool isWinner = false}) {
    return Card(
      elevation: isWinner ? 8 : 4,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isWinner ? AppSpacing.xl : AppSpacing.lg),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: color, width: 4)),
        ),
        child: Column(
          children: [
            Icon(Icons.emoji_events, color: color, size: isWinner ? 64 : 48),
            const SizedBox(height: AppTokens.space8),
            Text(
              pos,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: AppTokens.space12),
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isWinner ? 20 : 18, 
                fontWeight: FontWeight.bold
              ),
            ),
            Text('Marks: $pct', style: const TextStyle(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _buildFullRankingsTable(List<ResultModel> results, StudentProvider studentProvider) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Text(
              'Complete Class Rankings',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppTokens.font15),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Rank')),
                DataColumn(label: Text('Roll No')),
                DataColumn(label: Text('Student Name')),
                DataColumn(label: Text('Total Marks')),
                DataColumn(label: Text('Percentage')),
                DataColumn(label: Text('Grade')),
              ],
              rows: results.map((r) {
                return _buildRankingRow(
                  r.rank ?? 0,
                  studentProvider.students.where((s) => s.id == r.studentId).firstOrNull?.rollNo ?? '-',
                  studentProvider.fullNameById(r.studentId),
                  '${r.totalObtained.toStringAsFixed(0)}/${r.totalMarks.toStringAsFixed(0)}',
                  '${r.percentage.toStringAsFixed(1)}%',
                  r.grade ?? '-',
                );
              }).toList(),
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
