import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class TransportRoutesScreen extends StatefulWidget {
  const TransportRoutesScreen({super.key});

  @override
  State<TransportRoutesScreen> createState() => _TransportRoutesScreenState();
}

class _TransportRoutesScreenState extends State<TransportRoutesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleNoController = TextEditingController();
  final _routeNameController = TextEditingController();
  final _feeController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _vehicleNoController.dispose();
    _routeNameController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  void _addRoute() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Simulate API call
      Future.delayed(const Duration(seconds: 1), () {
        final route = TransportRoute(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          vehicleNo: _vehicleNoController.text,
          routeName: _routeNameController.text,
          fee: double.parse(_feeController.text),
        );

        if (!mounted) return;
        context.read<TransportProvider>().addRoute(route);

        setState(() {
          _isLoading = false;
        });

        _vehicleNoController.clear();
        _routeNameController.clear();
        _feeController.clear();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Route added successfully!')),
          );
        }
      });
    }
  }

  void _deleteRoute(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Route'),
        content: const Text('Are you sure you want to delete this route?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<TransportProvider>().deleteRoute(id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Route deleted successfully!')),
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
    final isMobile = ResponsiveSize.isMobile(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ModuleHeader(
            title: 'Transport Routes',
            subtitle: 'Manage vehicle routes and transportation fees',
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    if (!isMobile)
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'Vehicle No',
                              hint: 'Enter vehicle number',
                              controller: _vehicleNoController,
                              required: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Vehicle No is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: CustomTextField(
                              label: 'Route Name',
                              hint: 'Enter route name',
                              controller: _routeNameController,
                              required: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Route Name is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: CustomTextField(
                              label: 'Fee',
                              hint: 'Enter fee amount',
                              controller: _feeController,
                              keyboardType: TextInputType.number,
                              required: true,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Fee is required';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Enter a valid amount';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          CustomTextField(
                            label: 'Vehicle No',
                            hint: 'Enter vehicle number',
                            controller: _vehicleNoController,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Vehicle No is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          CustomTextField(
                            label: 'Route Name',
                            hint: 'Enter route name',
                            controller: _routeNameController,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Route Name is required';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          CustomTextField(
                            label: 'Fee',
                            hint: 'Enter fee amount',
                            controller: _feeController,
                            keyboardType: TextInputType.number,
                            required: true,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Fee is required';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Enter a valid amount';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryButton(
                      label: 'Add Route',
                      onPressed: _addRoute,
                      isLoading: _isLoading,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Consumer<TransportProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const LoadingWidget();
              }

              if (provider.routes.isEmpty) {
                return const EmptyState(
                  icon: Icons.directions_bus,
                  title: 'No Routes',
                  message: 'Add a transport route to see it here',
                );
              }

              return Container(
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    const DataTableHeader(
                      columns: ['Vehicle', 'Route', 'Fee', 'Actions'],
                      columnWidths: [150, 150, 100, 80],
                    ),
                    ...provider.routes.asMap().entries.map((entry) {
                      final index = entry.key;
                      final route = entry.value;
                      return DataTableRow(
                        values: [
                          route.vehicleNo,
                          route.routeName,
                          '₹${route.fee.toStringAsFixed(2)}',
                        ],
                        columnWidths: [150, 150, 100],
                        onDelete: () => _deleteRoute(route.id),
                        isEven: index % 2 == 0,
                      );
                    }),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
