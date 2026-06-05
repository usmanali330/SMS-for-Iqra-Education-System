import 'package:flutter/material.dart';
import '../../themes/app_colors.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class ParentReportsScreen extends StatelessWidget {
  const ParentReportsScreen({super.key});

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
              title: 'Report Cards',
              subtitle: 'Download and view your child\'s academic performance reports',
            ),
            const SizedBox(height: 40),

            const EmptyState(
              icon: Icons.assignment_rounded,
              title: 'No Report Cards Available',
              message: 'Report cards will be available here after the final examinations are processed.',
            ),
          ],
        ),
      ),
    );
  }
}
