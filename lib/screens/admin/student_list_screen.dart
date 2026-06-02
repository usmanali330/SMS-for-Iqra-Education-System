import 'package:flutter/material.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, String>> _allStudents = [
    {
      'id': 'STD001',
      'name': 'John Doe',
      'class': '10th',
      'section': 'A',
      'parent': 'Michael Doe',
      'phone': '1234567890',
      'status': 'Active',
    },
    {
      'id': 'STD002',
      'name': 'Jane Smith',
      'class': '9th',
      'section': 'B',
      'parent': 'Robert Smith',
      'phone': '0987654321',
      'status': 'Active',
    },
    {
      'id': 'STD003',
      'name': 'Alice Johnson',
      'class': '10th',
      'section': 'A',
      'parent': 'William Johnson',
      'phone': '1122334455',
      'status': 'Inactive',
    },
  ];

  List<Map<String, String>> _filteredStudents = [];

  @override
  void initState() {
    super.initState();
    _filteredStudents = _allStudents;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredStudents = _allStudents.where((student) {
        return student['name']!.toLowerCase().contains(query) ||
            student['id']!.toLowerCase().contains(query);
      }).toList();
    });
  }

  void _handleEdit(Map<String, String> student) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Edit ${student['name']}')));
  }

  void _handleDelete(Map<String, String> student) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete ${student['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _allStudents.removeWhere((s) => s['id'] == student['id']);
                _onSearchChanged();
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Student deleted successfully')),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.errorRed),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Student Directory',
            subtitle: 'Manage and view all registered students',
          ),
          const SizedBox(height: AppSpacing.xl),
          _buildFilters(),
          const SizedBox(height: AppSpacing.lg),
          _buildStudentTable(),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: ResponsiveSize.isMobile(context) ? double.infinity : 300,
              child: CustomTextField(
                controller: _searchController,
                hint: 'Search by name or ID...',
                prefixIcon: Icons.search,
              ),
            ),
            PrimaryButton(
              label: 'Add Student',
              onPressed: () {},
              icon: Icons.add_rounded,
              width: ResponsiveSize.isMobile(context) ? double.infinity : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentTable() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = ResponsiveSize.isMobile(context);
          final List<String> columns = isMobile
              ? ['ID', 'Name', 'Class']
              : ['ID', 'Name', 'Class', 'Parent', 'Status'];
          final List<double> widths = isMobile
              ? [80, 200, 100]
              : [100, 250, 150, 200, 120];

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: isMobile ? 500 : constraints.maxWidth,
              ),
              child: Column(
                children: [
                  DataTableHeader(
                    columns: columns,
                    columnWidths: widths,
                    showActions: true,
                  ),
                  if (_filteredStudents.isEmpty)
                    const EmptyState(
                      icon: Icons.person_search_rounded,
                      title: 'No students found',
                      message: 'Try adjusting your search query',
                    )
                  else
                    ...List.generate(_filteredStudents.length, (index) {
                      final student = _filteredStudents[index];
                      final List<String> values = isMobile
                          ? [
                              student['id']!.toString(),
                              student['name']!.toString(),
                              student['class']!.toString(),
                            ]
                          : [
                              student['id']!.toString(),
                              student['name']!.toString(),
                              '${student['class']} (${student['section']})',
                              student['parent']!.toString(),
                              student['status']!.toString(),
                            ];

                      return DataTableRow(
                        isEven: index % 2 != 0,
                        values: values,
                        columnWidths: widths,
                        onTap: () {},
                        onEdit: () => _handleEdit(student),
                        onDelete: () => _handleDelete(student),
                      );
                    }),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
