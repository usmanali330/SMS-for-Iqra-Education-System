import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../providers/student_provider.dart';
import '../themes/app_tokens.dart';

class TransportRoutesScreen extends StatefulWidget {
  final bool fromAdministrator;

  const TransportRoutesScreen({
    super.key,
    this.fromAdministrator = false,
  });

  @override
  State<TransportRoutesScreen> createState() => _TransportRoutesScreenState();
}

class _TransportRoutesScreenState extends State<TransportRoutesScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _vehicleNoController = TextEditingController();
  final _vehicleNameController = TextEditingController();
  final _driverNameController = TextEditingController();
  final _routeController = TextEditingController();
  final _capacityController = TextEditingController();
  bool _isLoading = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransportProvider>().loadVehicles();
      context.read<TransportProvider>().loadAssignments();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _vehicleNoController.dispose();
    _vehicleNameController.dispose();
    _driverNameController.dispose();
    _routeController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  Future<void> _showMaintenanceLogs(BuildContext context, TransportVehicle vehicle) async {
    final provider = context.read<TransportProvider>();
    await provider.fetchMaintenanceLogs(int.parse(vehicle.id!));
    
    if (!mounted || !context.mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Maintenance Logs: ${vehicle.vehicleName}'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showAddMaintenanceDialog(context, vehicle);
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Add Repair'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Flexible(
                child: Consumer<TransportProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) return const LoadingWidget();
                    if (provider.maintenanceLogs.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: Text('No maintenance records found.'),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      itemCount: provider.maintenanceLogs.length,
                      itemBuilder: (context, index) {
                        final log = provider.maintenanceLogs[index];
                        return ListTile(
                          title: Text(log.maintenanceType),
                          subtitle: Text('${log.maintenanceDate.toString().split(' ')[0]} - ${log.description}'),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '\$${log.cost.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.errorRed),
                              ),
                              GestureDetector(
                                onTap: () => provider.deleteMaintenance(log.id!, int.parse(vehicle.id!)),
                                child: const Icon(Icons.delete_outline, size: 16, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _showAddMaintenanceDialog(BuildContext context, TransportVehicle vehicle) async {
    final typeController = TextEditingController();
    final costController = TextEditingController();
    final descController = TextEditingController();
    final perfController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Repair/Maintenance'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'Type',
                hint: 'e.g., Oil Change, Tire Replacement',
                controller: typeController,
                required: true,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextField(
                label: 'Cost',
                hint: '0.00',
                controller: costController,
                keyboardType: TextInputType.number,
                required: true,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextField(
                label: 'Description',
                hint: 'Enter details',
                controller: descController,
              ),
              const SizedBox(height: AppSpacing.md),
              CustomTextField(
                label: 'Performed By',
                hint: 'Mechanic name or Shop',
                controller: perfController,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final maintenance = VehicleMaintenance(
                  vehicleId: int.parse(vehicle.id!),
                  maintenanceDate: DateTime.now(),
                  maintenanceType: typeController.text,
                  cost: double.parse(costController.text),
                  description: descController.text,
                  performedBy: perfController.text,
                );
                await context.read<TransportProvider>().addMaintenance(maintenance);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Save Log'),
          ),
        ],
      ),
    );
  }

  Future<void> _addVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final vehicle = TransportVehicle(
        vehicleNumber: _vehicleNoController.text,
        vehicleName: _vehicleNameController.text,
        driverName: _driverNameController.text,
        route: _routeController.text,
        capacity: int.tryParse(_capacityController.text) ?? 40,
      );

      if (!mounted) return;
      await context.read<TransportProvider>().addVehicle(vehicle);

      _vehicleNoController.clear();
      _vehicleNameController.clear();
      _driverNameController.clear();
      _routeController.clear();
      _capacityController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not add vehicle. Please try again.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteVehicle(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: const Text('Are you sure you want to delete this vehicle?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.errorRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<TransportProvider>().deleteVehicle(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle deleted successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not delete vehicle. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Transport Management'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ModuleHeader(
                  title: 'Transport',
                  subtitle: 'Manage vehicles, drivers, and routes',
                  showBackButton: false,
                ),
                const SizedBox(height: AppSpacing.lg),
                TabBar(
                  controller: _tabController,
                  labelColor: AppTheme.primaryBlue,
                  unselectedLabelColor: AppTheme.secondaryGray,
                  indicatorColor: AppTheme.primaryBlue,
                  tabs: const [
                    Tab(text: 'All Vehicles'),
                    Tab(text: 'Vehicle Groups'),
                    Tab(text: 'Add Vehicle'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: All Vehicles
                _buildVehiclesList(context),
                // Tab 2: Vehicle Groups with Students
                _buildVehicleGroups(context),
                // Tab 3: Add Vehicle Form
                _buildAddVehicleForm(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehiclesList(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Consumer<TransportProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingWidget();
          }

          if (provider.vehicles.isEmpty) {
            return const EmptyState(
              icon: Icons.directions_bus,
              title: 'No Vehicles',
              message: 'Add a vehicle to see it here',
            );
          }

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = provider.vehicles[index];
              
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(AppSpacing.lg),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: vehicle.status == 'active'
                            ? [AppTheme.primaryBlue, AppTokens.success]
                            : [AppTheme.secondaryGray, AppTheme.errorRed],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Icon(
                      Icons.directions_bus_rounded,
                      color: AppTokens.white,
                      size: 28,
                    ),
                  ),
                  title: Text(
                    '${vehicle.vehicleName} (${vehicle.vehicleNumber})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.xs),
                      Text('Driver: ${vehicle.driverName}'),
                      const SizedBox(height: AppSpacing.xs),
                      Text('Route: ${vehicle.route}'),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 16,
                            color: AppTheme.primaryBlue,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text('Capacity: ${vehicle.capacity}'),
                          const SizedBox(width: AppSpacing.md),
                          Icon(
                            vehicle.status == 'active' ? Icons.check_circle : Icons.cancel,
                            size: 16,
                            color: vehicle.status == 'active' ? AppTokens.success : AppTokens.error,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            vehicle.status.toUpperCase(),
                            style: TextStyle(
                              color: vehicle.status == 'active' ? AppTokens.success : AppTokens.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.build_circle_outlined),
                        color: AppTheme.primaryBlue,
                        tooltip: 'Maintenance Logs',
                        onPressed: () => _showMaintenanceLogs(context, vehicle),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        color: AppTheme.errorRed,
                        onPressed: () => _deleteVehicle(vehicle.id!),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildVehicleGroups(BuildContext context) {
    return Consumer<TransportProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const LoadingWidget();
        }

        final vehicles = provider.vehicles.where((v) => v.status == 'active').toList();
        
        if (vehicles.isEmpty) {
          return const Center(
            child: EmptyState(
              icon: Icons.group_off,
              title: 'No Active Vehicles',
              message: 'Add vehicles to see groups here',
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          itemCount: vehicles.length,
          itemBuilder: (context, index) {
            final vehicle = vehicles[index];
            final students = provider.assignments
                .where((a) => a.vehicleId.toString() == vehicle.id)
                .toList();

            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: ExpansionTile(
                leading: Container(
                  padding: const EdgeInsets.all(AppTokens.space12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppTheme.primaryBlue, AppTokens.royalBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppTokens.radius12),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    color: AppTokens.white,
                    size: 28,
                  ),
                ),
                title: Text(
                  vehicle.vehicleName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppTokens.space4),
                    Text('${vehicle.vehicleNumber} • ${vehicle.route}'),
                    Text('Driver: ${vehicle.driverName}'),
                  ],
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12, vertical: AppTokens.space4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppTokens.radius16),
                  ),
                  child: Text(
                    '${students.length} Students',
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: AppTokens.font12,
                    ),
                  ),
                ),
                children: [
                  const Divider(height: 1),
                  // Assign Student Button
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _showAssignStudentDialog(context, vehicle),
                          icon: const Icon(Icons.person_add, size: 18),
                          label: const Text('Assign Student'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: AppTokens.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (students.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          Icon(
                            Icons.person_off,
                            size: 48,
                            color: AppTheme.textMuted,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'No students assigned',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: AppTokens.font14,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Click "Assign Student" to add students',
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: AppTokens.font12,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...students.map((assignment) {
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                          child: const Icon(
                            Icons.person,
                            color: AppTheme.primaryBlue,
                            size: 20,
                          ),
                        ),
                        title: Text(assignment.studentName ?? 'Student #${assignment.studentId}'),
                        subtitle: Text(
                          'Since: ${assignment.startDate.toString().split(' ')[0]}',
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8, vertical: AppTokens.space4),
                          decoration: BoxDecoration(
                            color: assignment.status == 'active'
                                ? AppTokens.success.withValues(alpha: 0.1)
                                : AppTokens.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppTokens.radius12),
                          ),
                          child: Text(
                            assignment.status.toUpperCase(),
                            style: TextStyle(
                              color: assignment.status == 'active'
                                  ? AppTokens.success
                                  : AppTokens.orange,
                              fontSize: AppTokens.font12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAddVehicleForm(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add New Vehicle',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AdaptiveFormGrid(
                  children: [
                    CustomTextField(
                      label: 'Vehicle Number',
                      hint: 'e.g., ABC-1234',
                      controller: _vehicleNoController,
                      required: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vehicle number is required';
                        }
                        return null;
                      },
                    ),
                    CustomTextField(
                      label: 'Vehicle Name',
                      hint: 'e.g., School Bus 1',
                      controller: _vehicleNameController,
                      required: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vehicle name is required';
                        }
                        return null;
                      },
                    ),
                    CustomTextField(
                      label: 'Driver Name',
                      hint: 'Enter driver name',
                      controller: _driverNameController,
                      required: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Driver name is required';
                        }
                        return null;
                      },
                    ),
                    CustomTextField(
                      label: 'Route',
                      hint: 'e.g., Route A - City Center',
                      controller: _routeController,
                      required: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Route is required';
                        }
                        return null;
                      },
                    ),
                    CustomTextField(
                      label: 'Capacity',
                      hint: 'e.g., 40',
                      controller: _capacityController,
                      keyboardType: TextInputType.number,
                      required: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Capacity is required';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: 'Add Vehicle',
                  onPressed: _addVehicle,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Show dialog to assign student to vehicle
  Future<void> _showAssignStudentDialog(BuildContext context, TransportVehicle vehicle) async {
    final studentProvider = context.read<StudentProvider>();
    final transportProvider = context.read<TransportProvider>();
    
    // Load students if not already loaded
    if (studentProvider.students.isEmpty) {
      await studentProvider.fetchStudents(refresh: true);
    }
    
    if (!mounted || !context.mounted) return;
    
    // Get already assigned student IDs for this vehicle
    final assignedStudentIds = transportProvider.assignments
        .where((a) => a.vehicleId.toString() == vehicle.id)
        .map((a) => a.studentId)
        .toSet();
    
    // Filter out already assigned students
    final availableStudents = studentProvider.students
        .where((s) => s.id != null && !assignedStudentIds.contains(s.id))
        .toList();
    final availableStudentsById = {
      for (final student in availableStudents) student.id!: student,
    };
    
    if (!mounted) return;
    
    int? selectedStudentId;
    
    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Assign Student to Vehicle'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vehicle: ${vehicle.vehicleName} (${vehicle.vehicleNumber})',
                  style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppTokens.space16),
                if (availableStudents.isEmpty)
                  const Text(
                    'No students available to assign.\nAll students are already assigned or no students exist.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  )
                else
                  DropdownButtonFormField<int>(
                    key: ValueKey(
                      'transport-student-$selectedStudentId-${availableStudentsById.keys.join(",")}',
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Select Student',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    hint: const Text('Choose a student'),
                    initialValue:
                        availableStudentsById.containsKey(selectedStudentId)
                        ? selectedStudentId
                        : null,
                    isExpanded: true,
                    items: availableStudentsById.values.map((student) {
                      return DropdownMenuItem<int>(
                        value: student.id!,
                        child: Text(
                          '${student.firstName} ${student.lastName ?? ''}'
                              .trim(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: availableStudentsById.isEmpty ? null : (value) {
                      setDialogState(() {
                        selectedStudentId = value;
                      });
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedStudentId == null
                  ? null
                  : () async {
                      Navigator.pop(dialogContext);
                      if (!mounted) return;
                      
                      try {
                        await transportProvider.assignStudent(
                          studentId: selectedStudentId!,
                          vehicleId: int.parse(vehicle.id!),
                          startDate: DateTime.now(),
                        );
                        
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text('Student assigned successfully!'),
                              backgroundColor: AppTokens.success,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: const Text('Could not assign student. Please try again.'),
                              backgroundColor: AppTokens.error,
                            ),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: AppTokens.white,
              ),
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
  }
}
