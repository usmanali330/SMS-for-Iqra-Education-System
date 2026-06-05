import 'package:flutter/material.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_theme.dart';

class StudentDuesScreen extends StatefulWidget {
  const StudentDuesScreen({super.key});

  @override
  State<StudentDuesScreen> createState() => _StudentDuesScreenState();
}

class _StudentDuesScreenState extends State<StudentDuesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, dynamic>> _allDues = [
    {
      'id': 'STD001',
      'name': 'John Doe',
      'class': '10th',
      'amount': 2500.0,
      'dueDate': '2023-10-15',
    },
    {
      'id': 'STD002',
      'name': 'Jane Smith',
      'class': '9th',
      'amount': 1800.0,
      'dueDate': '2023-10-12',
    },
    {
      'id': 'STD005',
      'name': 'Robert Brown',
      'class': '10th',
      'amount': 3000.0,
      'dueDate': '2023-10-20',
    },
  ];
  late List<Map<String, dynamic>> _filteredDues;

  @override
  void initState() {
    super.initState();
    _filteredDues = _allDues;
  }

  void _filterDues(String query) {
    setState(() {
      _filteredDues = _allDues.where((due) {
        final name = due['name'].toString().toLowerCase();
        final id = due['id'].toString().toLowerCase();
        final searchLower = query.toLowerCase();
        return name.contains(searchLower) || id.contains(searchLower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Pending Dues',
            subtitle: 'List of students with outstanding balances',
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: ResponsiveSize.isMobile(context) ? double.infinity : 350,
                child: CustomTextField(
                  controller: _searchController,
                  hint: 'Search by student name or ID...',
                  prefixIcon: Icons.search,
                  onChanged: _filterDues,
                ),
              ),
              SizedBox(
                width: ResponsiveSize.isMobile(context)
                    ? double.infinity
                    : null,
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Implement export
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('Export'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          OverflowFix.scrollableTable(
            context: context,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = ResponsiveSize.isMobile(context);
                  
                  if (isMobile) {
                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _filteredDues.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = _filteredDues[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            item['name'].toString(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text('ID: ${item['id']} | Class: ${item['class']}'),
                              const SizedBox(height: 4),
                              Text(
                                'Due: ₹${item['amount']}',
                                style: const TextStyle(
                                  color: AppTheme.danger,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryBlue),
                            onPressed: () {},
                          ),
                        );
                      },
                    );
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: Column(
                        children: [
                          const DataTableHeader(
                            columns: ['ID', 'Name', 'Class', 'Due Amount'],
                            columnWidths: [120, 250, 150, 150],
                            showActions: true,
                          ),
                          if (_filteredDues.isEmpty)
                            const EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'No results found',
                              message: 'Try adjusting your search query',
                            )
                          else
                            ...List.generate(_filteredDues.length, (index) {
                              final item = _filteredDues[index];
                              return DataTableRow(
                                isEven: index % 2 != 0,
                                values: [
                                  item['id'].toString(),
                                  item['name'].toString(),
                                  item['class'].toString(),
                                  '₹${item['amount']}',
                                ],
                                columnWidths: const [120, 250, 150, 150],
                                onTap: () {},
                                onEdit: () {},
                              );
                            }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
