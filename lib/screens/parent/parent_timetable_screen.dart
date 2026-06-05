import 'package:flutter/material.dart';
import '../../themes/app_colors.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class ParentTimetableScreen extends StatelessWidget {
  const ParentTimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Class Timetable',
              subtitle: 'Weekly schedule for your child\'s classes and sessions',
            ),
            const SizedBox(height: 40),

            const EmptyState(
              icon: Icons.calendar_today_rounded,
              title: 'Timetable Not Available',
              message: 'The class timetable has not been published yet. Please check back later.',
            ),
          ],
        ),
      ),
    );
  }
}
