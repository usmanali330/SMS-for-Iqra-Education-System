import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/event_provider.dart';
import '../../models/event_model.dart';
import 'package:intl/intl.dart';

class AddEventScreen extends StatefulWidget {
  final EventModel? event;
  const AddEventScreen({super.key, this.event});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateController = TextEditingController();
  String? _selectedEventType;

  final List<String> _eventTypes = [
    'Sports', 'Meeting', 'Holiday', 'Exam', 'Cultural', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.event != null) {
      _titleController.text = widget.event!.title ?? '';
      _descriptionController.text = widget.event!.description ?? '';
      _dateController.text = widget.event!.eventDate ?? '';
      _selectedEventType = widget.event!.eventType;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: widget.event?.eventDate != null 
          ? DateTime.parse(widget.event!.eventDate!) 
          : DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _saveEvent() async {
    if (_formKey.currentState!.validate()) {
      final event = EventModel(
        id: widget.event?.id,
        title: _titleController.text,
        description: _descriptionController.text,
        eventDate: _dateController.text,
        eventType: _selectedEventType,
      );

      final provider = context.read<EventProvider>();
      bool success;
      if (widget.event == null) {
        success = await provider.addEvent(event);
      } else {
        success = await provider.updateEvent(event);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Event saved successfully')),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save event')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.event == null ? 'Add Event' : 'Edit Event',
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
                        label: 'Event Title',
                        controller: _titleController,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter a title' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Description',
                        controller: _descriptionController,
                        maxLines: 3,
                        validator: (val) => val == null || val.isEmpty ? 'Please enter a description' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomTextField(
                        label: 'Event Date',
                        controller: _dateController,
                        readOnly: true,
                        onTap: _selectDate,
                        validator: (val) => val == null || val.isEmpty ? 'Please select a date' : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      CustomDropdown<String>(
                        label: 'Event Type',
                        value: _selectedEventType,
                        items: _eventTypes,
                        itemLabelBuilder: (type) => type,
                        onChanged: (val) => setState(() => _selectedEventType = val),
                        validator: (val) => val == null ? 'Please select an event type' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                label: widget.event == null ? 'Create Event' : 'Update Event',
                onPressed: _saveEvent,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
