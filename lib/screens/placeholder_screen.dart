import 'package:flutter/material.dart';
import '../widgets/widgets.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: EmptyState(
        icon: Icons.construction_rounded,
        title: 'Under Development',
        message:
            '$title is currently being developed and will be available in a future update.',
        onRetry: () => Navigator.of(context).pop(),
      ),
    );
  }
}
