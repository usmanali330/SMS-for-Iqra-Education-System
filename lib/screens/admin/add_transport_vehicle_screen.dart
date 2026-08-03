import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/transport_provider.dart';
import '../../models/models.dart';

class AddTransportVehicleScreen extends StatefulWidget {
  final TransportVehicle? vehicle;
  const AddTransportVehicleScreen({super.key, this.vehicle});

  @override
  State<AddTransportVehicleScreen> createState() => _AddTransportVehicleScreenState();
}

class _AddTransportVehicleScreenState extends State<AddTransportVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleNoController = TextEditingController();
  final _vehicleNameController = TextEditingController();
  final _driverNameController = TextEditingController();
  final _driverPhoneController = TextEditingController();
  final _capacityController = TextEditingController();
  final _routeController = TextEditingController();
  String? _selectedType;

  final List<String> _vehicleTypes = ['Bus', 'Van', 'Car', 'Other'];

  @override
  void initState() {
    super.initState();
    if (widget.vehicle != null) {
      _vehicleNoController.text = widget.vehicle!.vehicleNumber;
      _vehicleNameController.text = widget.vehicle!.vehicleName;
      _driverNameController.text = widget.vehicle!.driverName;
      _driverPhoneController.text = widget.vehicle!.driverPhone;
      _capacityController.text = widget.vehicle!.capacity.toString();
      _routeController.text = widget.vehicle!.route;
      _selectedType = widget.vehicle!.vehicleType;
    }
  }

  @override
  void dispose() {
    _vehicleNoController.dispose();
    _vehicleNameController.dispose();
    _driverNameController.dispose();
    _driverPhoneController.dispose();
    _capacityController.dispose();
    _routeController.dispose();
    super.dispose();
  }

  void _saveVehicle() async {
    if (_formKey.currentState!.validate()) {
      final vehicle = TransportVehicle(
        id: widget.vehicle?.id,
        vehicleNumber: _vehicleNoController.text,
        vehicleName: _vehicleNameController.text,
        vehicleType: _selectedType ?? 'Bus',
        driverName: _driverNameController.text,
        driverPhone: _driverPhoneController.text,
        capacity: int.tryParse(_capacityController.text) ?? 40,
        route: _routeController.text,
      );

      final provider = context.read<TransportProvider>();
      bool success;
      if (widget.vehicle == null) {
        success = await provider.addVehicle(vehicle);
      } else {
        success = await provider.updateVehicle(vehicle);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vehicle saved successfully')),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save vehicle')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.vehicle == null ? 'Add Vehicle' : 'Edit Vehicle',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModuleHeader(
                title: widget.vehicle == null ? 'Add Vehicle' : 'Edit Vehicle',
                subtitle: 'Enter vehicle and driver details',
                showBackButton: false,
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      CustomTextField(
                        label: 'Vehicle Number',
                        controller: _vehicleNoController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter vehicle number' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Vehicle Name',
                        controller: _vehicleNameController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter vehicle name' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomDropdown<String>(
                        label: 'Vehicle Type',
                        value: _selectedType,
                        items: _vehicleTypes,
                        itemLabelBuilder: (type) => type,
                        onChanged: (val) => setState(() => _selectedType = val),
                        validator: (val) => val == null ? 'Please select a type' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Driver Name',
                        controller: _driverNameController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter driver name' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Driver Phone',
                        controller: _driverPhoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Route',
                        controller: _routeController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter route' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Capacity',
                        controller: _capacityController,
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter capacity' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: widget.vehicle == null ? 'Add Vehicle' : 'Update Vehicle',
                onPressed: _saveVehicle,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
