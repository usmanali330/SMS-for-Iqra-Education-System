import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class ExaminationScreen extends StatelessWidget {
  const ExaminationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().currentUser;
    final isAdmin = user?.role == 'Admin';

    final allFeatures = [
      (
        icon: Icons.assignment,
        title: 'Examinations',
        description: 'Manage examinations setup.',
        onTap: () => _navigateTo(context, 'examinations'),
        adminOnly: true,
      ),
      (
        icon: Icons.class_,
        title: 'Class',
        description: 'Manage class records.',
        onTap: () => _navigateTo(context, 'classes'),
        adminOnly: true,
      ),
      (
        icon: Icons.file_download,
        title: 'DMC',
        description: 'Open DMC generation page.',
        onTap: () => _navigateTo(context, 'dmc'),
        adminOnly: false,
      ),
      (
        icon: Icons.trending_up,
        title: 'Promotion',
        description: 'Open student promotion area.',
        onTap: () => _navigateTo(context, 'promotion'),
        adminOnly: true,
      ),
      (
        icon: Icons.star,
        title: 'Position Holder',
        description: 'Open result reporting area.',
        onTap: () => _navigateTo(context, 'position_holder'),
        adminOnly: false,
      ),
      (
        icon: Icons.block,
        title: 'Exclude Students',
        description: 'Open exam student exclusion workspace.',
        onTap: () => _navigateTo(context, 'exclude_students'),
        adminOnly: true,
      ),
      (
        icon: Icons.description,
        title: 'Blank Award List',
        description: 'Open blank award list workspace.',
        onTap: () => _navigateTo(context, 'blank_award'),
        adminOnly: false,
      ),
      (
        icon: Icons.bar_chart,
        title: 'Marks',
        description: 'Open marks entry and management.',
        onTap: () => _navigateTo(context, 'marks'),
        adminOnly: false,
      ),
      (
        icon: Icons.subject,
        title: 'Subjects',
        description: 'Open subject management.',
        onTap: () => _navigateTo(context, 'subjects'),
        adminOnly: true,
      ),
      (
        icon: Icons.assessment,
        title: 'Result Summary',
        description: 'Open result summary reports.',
        onTap: () => _navigateTo(context, 'result_summary'),
        adminOnly: false,
      ),
      (
        icon: Icons.visibility,
        title: 'View Promotions',
        description: 'Open students list for promotion status.',
        onTap: () => _navigateTo(context, 'view_promotions'),
        adminOnly: false,
      ),
      (
        icon: Icons.receipt,
        title: 'Roll No Slip',
        description: 'Open roll number slip workspace.',
        onTap: () => _navigateTo(context, 'roll_slip'),
        adminOnly: false,
      ),
      (
        icon: Icons.add_circle,
        title: 'Include Students',
        description: 'Open exam student inclusion workspace.',
        onTap: () => _navigateTo(context, 'include_students'),
        adminOnly: true,
      ),
      (
        icon: Icons.link,
        title: 'Associate Subject Class',
        description: 'Open subject-class mapping area.',
        onTap: () => _navigateTo(context, 'associate_subject'),
        adminOnly: true,
      ),
      (
        icon: Icons.event_note,
        title: 'Exam Attendance Sheet',
        description: 'Open exam attendance sheet workspace.',
        onTap: () => _navigateTo(context, 'attendance_sheet'),
        adminOnly: false,
      ),
      (
        icon: Icons.grade,
        title: 'Grading System',
        description: 'Configure grade ranges and criteria.',
        onTap: () => _navigateTo(context, 'exam_grading'),
        adminOnly: true,
      ),
      (
        icon: Icons.calendar_month,
        title: 'Date Sheet',
        description: 'View or manage exam date sheets.',
        onTap: () => _navigateTo(context, 'date_sheet'),
        adminOnly: false,
      ),
      (
        icon: Icons.edit_note_rounded,
        title: 'Monthly Test',
        description: 'Create and manage monthly tests.',
        onTap: () => _navigateTo(context, 'monthly_test'),
        adminOnly: false,
      ),
      (
        icon: Icons.drive_file_rename_outline_rounded,
        title: 'Test Marks Entry',
        description: 'Enter marks for monthly tests.',
        onTap: () => _navigateTo(context, 'test_marks'),
        adminOnly: false,
      ),
    ];

    final features = allFeatures.where((f) => !f.adminOnly || isAdmin).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Examination Management',
            subtitle: 'Configure exams, enter marks, and generate reports.',
          ),
          const SizedBox(height: AppSpacing.xl),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: ResponsiveSize.isMobile(context) ? 2 : 4,
              crossAxisSpacing: AppSpacing.lg,
              mainAxisSpacing: AppSpacing.lg,
              childAspectRatio: ResponsiveSize.isMobile(context) ? 1.0 : 1.2,
            ),
            itemCount: features.length,
            itemBuilder: (context, index) {
              final feature = features[index];
              return FeatureCard(
                icon: feature.icon,
                title: feature.title,
                description: feature.description,
                onTap: feature.onTap,
              );
            },
          ),
        ],
      ),
    );
  }

  void _navigateTo(BuildContext context, String path) {
    context.go('/examination/$path');
  }
}
