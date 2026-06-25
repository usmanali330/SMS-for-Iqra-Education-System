import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/hostel_provider.dart';
import '../../models/hostel_model.dart';

class AddHostelScreen extends StatefulWidget {
  final Hostel? hostel;
  const AddHostelScreen({super.key, this.hostel});

  @override
  State<AddHostelScreen> createState() => _AddHostelScreenState();
}

class _AddHostelScreenState extends State<AddHostelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _wardenNameController = TextEditingController();
  final _wardenPhoneController = TextEditingController();
  final _totalRoomsController = TextEditingController();
  String? _selectedType;

  final List<String> _hostelTypes = ['Boys', 'Girls', 'Co-ed'];

  @override
  void initState() {
    super.initState();
    if (widget.hostel != null) {
      _nameController.text = widget.hostel!.name;
      _addressController.text = widget.hostel!.address;
      _wardenNameController.text = widget.hostel!.wardenName;
      _wardenPhoneController.text = widget.hostel!.wardenPhone;
      _totalRoomsController.text = widget.hostel!.totalRooms.toString();
      _selectedType = widget.hostel!.type;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _wardenNameController.dispose();
    _wardenPhoneController.dispose();
    _totalRoomsController.dispose();
    super.dispose();
  }

  void _saveHostel() async {
    if (_formKey.currentState!.validate()) {
      final hostel = Hostel(
        id: widget.hostel?.id,
        name: _nameController.text,
        type: _selectedType ?? 'Boys',
        address: _addressController.text,
        wardenName: _wardenNameController.text,
        wardenPhone: _wardenPhoneController.text,
        totalRooms: int.tryParse(_totalRoomsController.text) ?? 0,
      );

      final provider = context.read<HostelProvider>();
      bool success;
      if (widget.hostel == null) {
        success = await provider.addHostel(hostel);
      } else {
        success = await provider.updateHostel(hostel);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Hostel saved successfully')),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save hostel')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.hostel == null ? 'Add Hostel' : 'Edit Hostel',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    children: [
                      CustomTextField(
                        label: 'Hostel Name',
                        controller: _nameController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter a name' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomDropdown<String>(
                        label: 'Hostel Type',
                        value: _selectedType,
                        items: _hostelTypes,
                        itemLabelBuilder: (type) => type,
                        onChanged: (val) => setState(() => _selectedType = val),
                        validator: (val) => val == null ? 'Please select a type' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Address',
                        controller: _addressController,
                        maxLines: 2,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter address' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Warden Name',
                        controller: _wardenNameController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter warden name' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Warden Phone',
                        controller: _wardenPhoneController,
                        keyboardType: TextInputType.phone,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter warden phone' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Total Rooms',
                        controller: _totalRoomsController,
                        keyboardType: TextInputType.number,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter total rooms' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: widget.hostel == null ? 'Create Hostel' : 'Update Hostel',
                onPressed: _saveHostel,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
