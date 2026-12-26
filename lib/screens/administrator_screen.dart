import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/utils.dart';
import '../themes/app_tokens.dart';
import '../widgets/widgets.dart';

class AdministratorScreen extends StatelessWidget {
  const AdministratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppTokens.desktopPagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Administrator',
            subtitle:
                'Manage school staff, students, and academic configurations.',
          ),
          const SizedBox(height: AppTokens.space32),
          _buildGrid(context),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final List<
      ({IconData icon, String title, String description, String? route})
    >
    items = [
      (
        icon: Icons.menu_book_rounded,
        title: 'Homework Management',
        description: 'Assign homework and print the daily class diary.',
        route: '/administrator/homework',
      ),
      (
        icon: Icons.task_alt_rounded,
        title: 'Tasks & Duties',
        description: 'Assign staff tasks and manage recurring duty rosters.',
        route: '/administrator/tasks-duties',
      ),
      (
        icon: Icons.person_search_rounded,
        title: 'Admission Inquiries',
        description: 'Track admission prospects, follow-ups, and conversions.',
        route: '/administrator/admission-inquiries',
      ),
      (
        icon: Icons.fact_check_rounded,
        title: 'Syllabus Tracking',
        description: 'Plan topics and monitor completion.',
        route: '/administrator/development',
      ),
      (
        icon: Icons.gavel_rounded,
        title: 'Student Discipline',
        description: 'Record incidents, actions, and reports.',
        route: '/administrator/development?tab=discipline',
      ),
      (
        icon: Icons.insights_rounded,
        title: 'Teacher Performance',
        description: 'Review monthly or term evaluations.',
        route: '/administrator/development?tab=performance',
      ),
      (
        icon: Icons.person_add_alt_1_rounded,
        title: 'Add Teacher',
        description: 'Register new teaching faculty members.',
        route: '/teachers/add?from=administrator',
      ),
      (
        icon: Icons.person_add_rounded,
        title: 'Add Student',
        description: 'Admission form for new students.',
        route: '/students/add?from=administrator',
      ),
      (
        icon: Icons.card_membership_rounded,
        title: 'BIRTH CERTIFICATE',
        description: 'Select a class and student to print a birth certificate.',
        route: '/administrator/birth-certificate',
      ),
      (
        icon: Icons.workspace_premium_rounded,
        title: 'CHARACTER CERTIFICATE',
        description:
            'Select a class and student to print a character certificate.',
        route: '/administrator/character-certificate',
      ),
      (
        icon: Icons.workspace_premium_rounded,
        title: 'EXPERIENCE CERTIFICATE',
        description: 'Create and print a staff experience certificate.',
        route: '/administrator/experience-certificate',
      ),
      (
        icon: Icons.format_list_bulleted_rounded,
        title: 'All Students',
        description: 'View, add, edit and delete student records.',
        route: '/students?from=administrator',
      ),
      (
        icon: Icons.class_rounded,
        title: 'Class Setup',
        description: 'Configure sections and classrooms.',
        route: '/classes?from=administrator',
      ),
      (
        icon: Icons.subject_rounded,
        title: 'Subject Management',
        description: 'Define course curriculum and subjects.',
        route: '/administrator/add-subject',
      ),
      (
        icon: Icons.assignment_rounded,
        title: 'Examination',
        description: 'Set up exam schedules and sessions.',
        route: '/administrator/add-exam',
      ),
      (
        icon: Icons.how_to_reg_rounded,
        title: 'Attendance',
        description: 'Daily attendance tracking for classes.',
        route: '/administrator/add-attendance',
      ),
      (
        icon: Icons.announcement_rounded,
        title: 'Notice Board',
        description: 'Post updates and announcements.',
        route: '/administrator/add-notice',
      ),
      (
        icon: Icons.grade_rounded,
        title: 'Add Result',
        description: 'Enter individual student marks.',
        route: '/administrator/add-result',
      ),
      (
        icon: Icons.payments_rounded,
        title: 'Add Fee',
        description: 'Create new fee records.',
        route: '/fees/add?from=administrator',
      ),
      (
        icon: Icons.directions_bus_rounded,
        title: 'Transport',
        description: 'Manage vehicles and routes.',
        route: '/transport?from=administrator',
      ),
      (
        icon: Icons.library_books_rounded,
        title: 'Library',
        description: 'Manage books and issued items.',
        route: '/library?from=administrator',
      ),
      (
        icon: Icons.hotel_rounded,
        title: 'Hostel',
        description: 'Manage hostels and room assignments.',
        route: '/hostel?from=administrator',
      ),
    ];

    return AdaptiveFormGrid(
      crossAxisCount: ResponsiveSize.getGridCrossAxisCount(context),
      children: items.map((item) {
        return ModuleGridItem(
          icon: item.icon,
          title: item.title,
          description: item.description,
          onTap: () {
            if (item.route != null) {
              context.push(item.route!);
            }
          },
        );
      }).toList(),
    );
  }
}
