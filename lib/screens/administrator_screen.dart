import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class AdministratorScreen extends StatelessWidget {
  const AdministratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Administrator',
            subtitle:
                'Manage school staff, students, and academic configurations.',
          ),
          const SizedBox(height: 32),
          _buildGrid(context),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final isTablet = ResponsiveSize.isTablet(context);

    final List<
      ({IconData icon, String title, String description, String? route})
    >
    items = [
      (
        icon: Icons.person_add_alt_1_rounded,
        title: 'Add Teacher',
        description: 'Register new teaching faculty members.',
        route: '/administrator/add-teacher',
      ),
      (
        icon: Icons.person_add_rounded,
        title: 'Add Student',
        description: 'Admission form for new students.',
        route: '/administrator/add-student',
      ),
      (
        icon: Icons.format_list_bulleted_rounded,
        title: 'Student Directory',
        description: 'Search and manage all student records.',
        route: '/administrator/student-list',
      ),
      (
        icon: Icons.group_add_rounded,
        title: 'Add Staff',
        description: 'Register administrative or support staff.',
        route: '/administrator/add-staff',
      ),
      (
        icon: Icons.class_rounded,
        title: 'Class Setup',
        description: 'Configure sections and classrooms.',
        route: '/administrator/add-class',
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
        route: '/administrator/add-fee',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 4),
        childAspectRatio: isMobile ? 0.9 : 1.15,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ModuleGridItem(
          icon: item.icon,
          title: item.title,
          description: item.description,
          onTap: () {
            if (item.route != null) {
              context.go(item.route!);
            }
          },
        );
      },
    );
  }
}
