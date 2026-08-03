import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/hostel_provider.dart';
import '../../providers/student_provider.dart';
import '../../models/hostel_model.dart';
import '../admin/add_hostel_screen.dart';

class HostelManagementScreen extends StatefulWidget {
  final bool fromAdministrator;

  const HostelManagementScreen({super.key, this.fromAdministrator = false});

  @override
  State<HostelManagementScreen> createState() => _HostelManagementScreenState();
}

class _HostelManagementScreenState extends State<HostelManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HostelProvider>().fetchHostels();
      context.read<HostelProvider>().fetchRooms(null);
      context.read<HostelProvider>().fetchAssignments();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final width = MediaQuery.sizeOf(context).width;
    final isTablet = width >= 600 && width < 1024;
    final pagePadding = isMobile
        ? AppSpacing.md
        : isTablet
        ? AppSpacing.lg
        : AppSpacing.xl;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Hostel Management'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              pagePadding,
              isMobile ? AppSpacing.md : AppSpacing.lg,
              pagePadding,
              isMobile ? AppSpacing.sm : AppSpacing.md,
            ),
            child: const _HostelHeroHeader(
              showBackButton: false,
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: pagePadding),
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primaryBlue,
              unselectedLabelColor: AppTheme.secondaryGray,
              indicatorColor: AppTheme.primaryBlue,
              labelPadding: EdgeInsets.symmetric(
                horizontal: isMobile ? AppSpacing.sm : AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              tabs: const [
                Tab(text: 'Hostels'),
                Tab(text: 'Rooms'),
                Tab(text: 'Assignments'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildHostelsTab(),
                _buildRoomsTab(),
                _buildAssignmentsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHostelsTab() {
    return Consumer<HostelProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const LoadingWidget();
        if (provider.hostels.isEmpty) {
          return EmptyState(
            icon: Icons.hotel,
            title: 'No Hostels',
            message: 'Add a hostel to get started',
            onButtonPressed: () => _navigateToAddHostel(),
            buttonLabel: 'Add Hostel',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: provider.hostels.length,
          itemBuilder: (context, index) {
            final hostel = provider.hostels[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  child: Icon(Icons.business, color: AppTheme.primaryBlue),
                ),
                title: Text(hostel.name),
                subtitle: Text('${hostel.type} • ${hostel.totalRooms} Rooms'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _navigateToAddHostel(hostel: hostel),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppTheme.errorRed,
                      ),
                      onPressed: () => _confirmDeleteHostel(hostel),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRoomsTab() {
    return Consumer<HostelProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const LoadingWidget();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _showAddRoomDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Room'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: provider.hostels.isEmpty
                  ? const Center(
                      child: Text('Add a hostel first to manage rooms'),
                    )
                  : provider.rooms.isEmpty
                  ? EmptyState(
                      icon: Icons.meeting_room,
                      title: 'No Rooms',
                      message: 'Add rooms to hostels to see them here',
                      onButtonPressed: () => _showAddRoomDialog(),
                      buttonLabel: 'Add Room',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      itemCount: provider.rooms.length,
                      itemBuilder: (context, index) {
                        final room = provider.rooms[index];
                        final hostel = provider.hostels.firstWhere(
                          (h) => h.id == room.hostelId,
                          orElse: () => Hostel(
                            name: 'Unknown',
                            type: '',
                            address: '',
                            wardenName: '',
                            wardenPhone: '',
                            totalRooms: 0,
                          ),
                        );
                        return Card(
                          child: ListTile(
                            title: Text(
                              'Room ${room.roomNumber} (${room.roomType})',
                            ),
                            subtitle: Text(
                              'Hostel: ${hostel.name} • Beds: ${room.occupiedBeds}/${room.capacity}',
                            ),
                            trailing: Text(
                              '\$${room.feePerMonth}/mo',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAssignmentsTab() {
    return Consumer<HostelProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return const LoadingWidget();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _showAssignStudentDialog(),
                    icon: const Icon(Icons.person_add),
                    label: const Text('Assign Student'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: provider.assignments.isEmpty
                  ? EmptyState(
                      icon: Icons.assignment_ind,
                      title: 'No Assignments',
                      message: 'No students assigned to hostels yet',
                      onButtonPressed: () => _showAssignStudentDialog(),
                      buttonLabel: 'Assign Student',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      itemCount: provider.assignments.length,
                      itemBuilder: (context, index) {
                        final assignment = provider.assignments[index];
                        return Card(
                          child: ListTile(
                            title: Text(
                              assignment.studentName ??
                                  'Student #${assignment.studentId}',
                            ),
                            subtitle: Text(
                              'Hostel: ${assignment.hostelName} • Room: ${assignment.roomNumber}',
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: assignment.status == 'active'
                                    ? Colors.green.withValues(alpha: 0.1)
                                    : Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                assignment.status.toUpperCase(),
                                style: TextStyle(
                                  color: assignment.status == 'active'
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddRoomDialog() async {
    final provider = context.read<HostelProvider>();
    if (provider.hostels.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a hostel first')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    final hostelsById = {
      for (final hostel in provider.hostels)
        if (hostel.id != null) hostel.id!: hostel,
    };
    String? selectedHostelId =
        hostelsById.isEmpty ? null : hostelsById.keys.first;
    final roomNoController = TextEditingController();
    final capacityController = TextEditingController();
    final feeController = TextEditingController();
    String selectedRoomType = 'Double';
    final roomTypes = ['Single', 'Double', 'Triple', 'Dormitory'];

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Hostel Room'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey(
                    'hostel-room-hostel-$selectedHostelId-${hostelsById.keys.join(",")}',
                  ),
                  initialValue: selectedHostelId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Select Hostel'),
                  items: hostelsById.values
                      .map(
                        (h) => DropdownMenuItem<String>(
                          value: h.id,
                          child: Text(h.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: hostelsById.isEmpty
                      ? null
                      : (val) => selectedHostelId = val,
                ),
                TextFormField(
                  controller: roomNoController,
                  decoration: const InputDecoration(labelText: 'Room Number'),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue: selectedRoomType,
                  decoration: const InputDecoration(labelText: 'Room Type'),
                  items: roomTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (val) => selectedRoomType = val!,
                ),
                TextFormField(
                  controller: capacityController,
                  decoration: const InputDecoration(
                    labelText: 'Capacity (Beds)',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: feeController,
                  decoration: const InputDecoration(labelText: 'Fee Per Month'),
                  keyboardType: TextInputType.number,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
            ElevatedButton(
            onPressed: selectedHostelId == null ? null : () async {
              if (formKey.currentState!.validate()) {
                final navigator = Navigator.of(context);
                final room = HostelRoom(
                  hostelId: selectedHostelId!,
                  roomNumber: roomNoController.text,
                  roomType: selectedRoomType,
                  capacity: int.parse(capacityController.text),
                  feePerMonth: double.parse(feeController.text),
                );
                await provider.addRoom(room);
                if (navigator.mounted) navigator.pop();
              }
            },
            child: const Text('Add Room'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAssignStudentDialog() async {
    final studentProvider = context.read<StudentProvider>();
    final hostelProvider = context.read<HostelProvider>();

    if (studentProvider.students.isEmpty) {
      await studentProvider.fetchStudents(refresh: true);
      if (!mounted) return;
    }

    if (hostelProvider.rooms.isEmpty) {
      // Need to fetch all rooms from all hostels.
      // Current fetchRooms takes hostelId. Let's add a global fetchAllRooms or iterate.
      // For now, let's assume we need to select hostel then room.
    }

    int? selectedStudentId;
    int? selectedRoomId;
    final studentsById = {
      for (final student in studentProvider.students)
        if (student.id != null) student.id!: student,
    };
    final availableRoomsById = {
      for (final room in hostelProvider.rooms.where((r) => r.availableBeds > 0))
        if (room.id != null && int.tryParse(room.id!) != null)
          int.parse(room.id!): room,
    };

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Assign Student to Hostel'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  key: ValueKey(
                    'hostel-student-$selectedStudentId-${studentsById.keys.join(",")}',
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Select Student',
                  ),
                  isExpanded: true,
                  items: studentsById.values
                      .map(
                        (s) => DropdownMenuItem<int>(
                          value: s.id,
                          child: Text(
                            '${s.firstName} ${s.lastName ?? ''}'.trim(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: studentsById.isEmpty
                      ? null
                      : (val) => setState(() => selectedStudentId = val),
                ),
                const SizedBox(height: 16),
                if (availableRoomsById.isEmpty)
                  const Text('No rooms available. Add rooms first.')
                else
                  DropdownButtonFormField<int>(
                    key: ValueKey(
                      'hostel-room-$selectedRoomId-${availableRoomsById.keys.join(",")}',
                    ),
                    decoration: const InputDecoration(labelText: 'Select Room'),
                    isExpanded: true,
                    items: availableRoomsById.values.map((r) {
                          final hostel = hostelProvider.hostels.firstWhere(
                            (h) => h.id == r.hostelId,
                            orElse: () => Hostel(
                              name: 'Unknown Hostel',
                              type: '',
                              address: '',
                              totalRooms: 0,
                              wardenName: '',
                              wardenPhone: '',
                            ),
                          );
                          return DropdownMenuItem<int>(
                            value: int.parse(r.id!),
                            child: Text(
                              '${hostel.name} - Room ${r.roomNumber}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        })
                        .toList(),
                    onChanged: availableRoomsById.isEmpty
                        ? null
                        : (val) => setState(() => selectedRoomId = val),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: (selectedStudentId == null || selectedRoomId == null)
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      final assignment = StudentHostelAssignment(
                        studentId: selectedStudentId!,
                        roomId: selectedRoomId!,
                        startDate: DateTime.now(),
                      );
                      await hostelProvider.assignStudent(assignment);
                      if (navigator.mounted) navigator.pop();
                    },
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToAddHostel({Hostel? hostel}) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => AddHostelScreen(hostel: hostel)));
    if (!mounted) return;
    await context.read<HostelProvider>().fetchHostels();
  }

  Future<void> _confirmDeleteHostel(Hostel hostel) async {
    final hostelProvider = context.read<HostelProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Hostel'),
        content: Text('Are you sure you want to delete ${hostel.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.errorRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await hostelProvider.deleteHostel(int.parse(hostel.id!));
    }
  }
}

class _HostelHeroHeader extends StatelessWidget {
  final bool showBackButton;

  const _HostelHeroHeader({required this.showBackButton});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1024;
    final horizontalPadding = isMobile
        ? AppSpacing.md
        : isTablet
        ? AppSpacing.lg
        : AppSpacing.xl;
    final verticalPadding = isMobile
        ? AppSpacing.md
        : isTablet
        ? AppSpacing.lg
        : AppSpacing.xl;
    final iconSize = isMobile ? 42.0 : 52.0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        verticalPadding,
        horizontalPadding,
        verticalPadding,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(isMobile ? 18 : 24),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showBackButton) ...[
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              tooltip: 'Back to Administrator',
              style: IconButton.styleFrom(
                backgroundColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.05,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(width: isMobile ? AppSpacing.sm : AppSpacing.md),
          ],
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(isMobile ? 14 : 16),
            ),
            child: Icon(
              Icons.hotel_rounded,
              color: AppTheme.primaryBlue,
              size: isMobile ? 22 : 28,
            ),
          ),
          SizedBox(width: isMobile ? AppSpacing.md : AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hostel Management',
                  maxLines: isMobile ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontSize: isMobile ? 21 : (isTablet ? 24 : 28),
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: isMobile ? AppSpacing.xs : AppSpacing.sm),
                Text(
                  'Manage hostels, rooms, and student accommodation',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
