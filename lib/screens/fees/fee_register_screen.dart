import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../widgets/widgets.dart';
import 'register/bills_tab.dart';
import 'register/cards_tab.dart';
import 'register/payments_tab.dart';
import 'register/settings_tab.dart';
import 'register/statement_tab.dart';
import 'register/students_tab.dart';

/// The fee system, one tab for each sheet of the school's fee workbook.
class FeeRegisterScreen extends StatelessWidget {
  static const tabs = [
    'students',
    'monthly',
    'bills',
    'payments',
    'cards',
    'statement',
    'settings',
  ];

  final String? initialTab;
  final bool duesOnly;

  const FeeRegisterScreen({super.key, this.initialTab, this.duesOnly = false});

  @override
  Widget build(BuildContext context) {
    final index = tabs.indexOf(initialTab ?? '');
    return DefaultTabController(
      key: ValueKey('$initialTab-$duesOnly'),
      length: tabs.length,
      initialIndex: index < 0 ? 0 : index,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ModuleHeader(
                title: 'Fees',
                subtitle: 'Students, monthly bills, payments and fee cards.',
                showBackButton: false,
              ),
              const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(text: 'Students'),
                  Tab(text: 'Monthly Bills'),
                  Tab(text: 'Bills'),
                  Tab(text: 'Payments'),
                  Tab(text: 'Print Cards'),
                  Tab(text: 'Student Statement'),
                  Tab(text: 'Settings'),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  physics: const NeverScrollableScrollPhysics(),
                  children:
                      [
                            StudentsTab(duesOnly: duesOnly),
                            const MonthlyBillsTab(),
                            const BillsTab(),
                            const PaymentsTab(),
                            const CardsTab(),
                            const StatementTab(),
                            const SettingsTab(),
                          ]
                          // Room for the floating field labels.
                          .map(
                            (tab) => Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: kIsWeb
                                  ? const Center(
                                      child: Text(
                                        'Fees need the desktop or mobile app.',
                                      ),
                                    )
                                  : tab,
                            ),
                          )
                          .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
