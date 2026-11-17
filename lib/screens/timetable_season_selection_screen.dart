import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TimetableSeasonSelectionScreen extends StatelessWidget {
  const TimetableSeasonSelectionScreen({super.key});

  static const _royalBlue = Color(0xFF12388E);
  static const _corporateBlue = Color(0xFF0A54BF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Time Table Management')),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 560;
                final cards = [
                  _seasonCard(context, 'Summer', Icons.wb_sunny_outlined, _royalBlue),
                  _seasonCard(context, 'Winter', Icons.ac_unit, _corporateBlue),
                ];
                return narrow
                    ? Column(mainAxisSize: MainAxisSize.min, children: [
                        cards[0], const SizedBox(height: 18), cards[1],
                      ])
                    : Row(children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: 20),
                        Expanded(child: cards[1]),
                      ]);
              },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _seasonCard(BuildContext context, String season, IconData icon, Color color) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/timetable/season/${season.toLowerCase()}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 220),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 54),
              const SizedBox(height: 18),
              Text('$season Time Table', style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _royalBlue, fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 12),
              Text('Open', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
