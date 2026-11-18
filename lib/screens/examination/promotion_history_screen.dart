import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/class_model.dart';
import '../../models/promotion_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/promotion_provider.dart';
import '../../providers/student_provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../themes/app_tokens.dart';

class PromotionHistoryScreen extends StatefulWidget {
  const PromotionHistoryScreen({super.key});

  @override
  State<PromotionHistoryScreen> createState() => _PromotionHistoryScreenState();
}

class _PromotionHistoryScreenState extends State<PromotionHistoryScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  int? _selectedClassId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PromotionProvider>().fetchAllPromotions();
      context.read<StudentProvider>().fetchStudents(refresh: true);
      context.read<ClassProvider>().fetchClasses(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PromotionModel> _filteredPromotions(
    List<PromotionModel> promotions,
    StudentProvider students,
  ) => promotions.where((promotion) {
    if (_selectedClassId != null && promotion.newClassId != _selectedClassId) return false;
    if (_search.isEmpty) return true;
    final student = students.students.where((item) => item.id == promotion.studentId);
    if (student.isEmpty) return false;
    final record = student.first;
    final name = '${record.firstName} ${record.lastName ?? ''}'.toLowerCase();
    return name.contains(_search) || (record.rollNo ?? '').toLowerCase().contains(_search);
  }).toList();

  @override
  Widget build(BuildContext context) {
    final promotions = context.watch<PromotionProvider>();
    final students = context.watch<StudentProvider>();
    return Scaffold(
      appBar: const CustomAppBar(title: 'Promotion History'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ModuleHeader(
              title: 'Promotion History',
              subtitle: 'View student advancement records',
              showBackButton: false,
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildFilters(context.read<ClassProvider>().classes),
            const SizedBox(height: AppSpacing.lg),
            if (promotions.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_filteredPromotions(promotions.promotions, students).isEmpty)
              const EmptyState(icon: Icons.history, title: 'No promotion history', message: 'Promotion records will appear here after students are promoted.')
            else
              _buildHistoryTable(_filteredPromotions(promotions.promotions, students), students, context.read<ClassProvider>()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters(List<ClassModel> classes) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            AdaptiveFormGrid(
              children: [
                CustomTextField(
                  controller: _searchController,
                  label: 'Student Name/Roll No',
                  hint: 'Search...',
                  prefixIcon: Icons.search,
                  onChanged: (value) => setState(() => _search = value.trim().toLowerCase()),
                ),
                CustomDropdown<int?>(
                  label: 'Current Class',
                  value: _selectedClassId,
                  items: [null, ...classes.where((item) => item.id != null).map((item) => item.id!)],
                  itemLabelBuilder: (id) => id == null ? 'All classes' : _className(id, classes),
                  onChanged: (value) => setState(() => _selectedClassId = value),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Search History',
              onPressed: () => setState(() => _search = _searchController.text.trim().toLowerCase()),
              icon: Icons.search,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  String _className(int? id, List<ClassModel> classes) {
    if (id == null) return '-';
    final matches = classes.where((item) => item.id == id);
    if (matches.isEmpty) return 'Class $id';
    final item = matches.first;
    return item.section?.isNotEmpty == true ? '${item.className} - ${item.section}' : item.className;
  }

  Widget _buildHistoryTable(
    List<PromotionModel> history,
    StudentProvider students,
    ClassProvider classes,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTokens.radius12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - (AppSpacing.lg * 2),
          ),
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Roll No')),
              DataColumn(label: Text('Student Name')),
              DataColumn(label: Text('Previous Class')),
              DataColumn(label: Text('New Class')),
              DataColumn(label: Text('Promotion Date')),
              DataColumn(label: Text('Status')),
            ],
            rows: history.map((promotion) {
              final records = students.students.where((student) => student.id == promotion.studentId);
              final student = records.isEmpty ? null : records.first;
              return DataRow(cells: [
                DataCell(Text(student?.rollNo ?? '-')),
                DataCell(Text(student == null ? 'Student #${promotion.studentId}' : '${student.firstName} ${student.lastName ?? ''}'.trim())),
                DataCell(Text(promotion.oldClassId == null ? promotion.oldClass : _className(promotion.oldClassId, classes.classes))),
                DataCell(Text(promotion.newClassId == null ? promotion.newClass : _className(promotion.newClassId, classes.classes))),
                DataCell(Text(promotion.promotedDate.split('T').first)),
                DataCell(const Text('Promoted')),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}
