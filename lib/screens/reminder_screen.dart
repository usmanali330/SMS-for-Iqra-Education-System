import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../themes/app_theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({super.key});

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedTarget = 'All';
  DateTime? _selectedDateTime;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        setState(() {
          _selectedDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  void _saveReminder() {
    if (_formKey.currentState!.validate()) {
      if (_selectedDateTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a reminder date and time'),
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      // Simulate API call
      Future.delayed(const Duration(seconds: 1), () {
        final reminder = Reminder(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          message: _messageController.text,
          target: _selectedTarget,
          remindAt: _selectedDateTime!,
          createdAt: DateTime.now(),
        );

        if (!mounted) return;
        context.read<ReminderProvider>().addReminder(reminder);

        setState(() {
          _isLoading = false;
        });

        _titleController.clear();
        _messageController.clear();
        _selectedTarget = 'All';
        _selectedDateTime = null;

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Reminder saved successfully!')),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveSize.isMobile(context);
    final user = context.watch<UserProvider>().currentUser;
    final isAdmin = user?.role == 'Admin';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ModuleHeader(
            title: 'Reminders',
            subtitle: isAdmin
                ? 'Schedule and manage automated reminders'
                : 'View your upcoming reminders and tasks',
          ),
          const SizedBox(height: AppSpacing.xl),
          if (isAdmin)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isMobile)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: CustomTextField(
                                label: 'Title',
                                hint: 'Enter title',
                                controller: _titleController,
                                required: true,
                                validator: (v) => v == null || v.isEmpty
                                    ? 'Title is required'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 2,
                              child: CustomDropdown<String>(
                                label: 'Target',
                                value: _selectedTarget,
                                items: AppConstants.notificationTargets,
                                itemLabelBuilder: (item) => item,
                                onChanged: (value) => setState(
                                  () => _selectedTarget = value ?? 'All',
                                ),
                                required: true,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.lg),
                            Expanded(
                              flex: 2,
                              child: _buildDateTimePickerField(context),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            CustomTextField(
                              label: 'Title',
                              hint: 'Enter title',
                              controller: _titleController,
                              required: true,
                              validator: (v) => v == null || v.isEmpty
                                  ? 'Title is required'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            CustomDropdown<String>(
                              label: 'Target',
                              value: _selectedTarget,
                              items: AppConstants.notificationTargets,
                              itemLabelBuilder: (item) => item,
                              onChanged: (value) => setState(
                                () => _selectedTarget = value ?? 'All',
                              ),
                              required: true,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildDateTimePickerField(context),
                          ],
                        ),
                      const SizedBox(height: AppSpacing.lg),
                      CustomTextField(
                        label: 'Message',
                        hint: 'Enter reminder message',
                        controller: _messageController,
                        maxLines: 3,
                        required: true,
                        validator: (v) => v == null || v.isEmpty
                            ? 'Message is required'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: 'Add Reminder',
                        onPressed: _saveReminder,
                        isLoading: _isLoading,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (isAdmin) const SizedBox(height: AppSpacing.xl),
          Consumer<ReminderProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) return const LoadingWidget();

              final visibleReminders = isAdmin
                  ? provider.reminders
                  : provider.reminders.where((r) {
                      return r.target == 'All' || r.target == 'Teachers';
                    }).toList();

              if (visibleReminders.isEmpty) {
                return const EmptyState(
                  icon: Icons.schedule,
                  title: 'No Reminders',
                  message: 'Schedule a reminder to see it here',
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visibleReminders.length,
                itemBuilder: (context, index) {
                  final reminder = visibleReminders[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  reminder.title,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  reminder.target,
                                  style: const TextStyle(
                                    color: AppTheme.primaryBlue,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            reminder.message,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule,
                                size: 16,
                                color: AppTheme.primaryBlue,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Remind at: ${DateFormat('dd/MM/yyyy HH:mm').format(reminder.remindAt)}',
                                style: const TextStyle(
                                  color: AppTheme.primaryBlue,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimePickerField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Remind At',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              TextSpan(
                text: ' *',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: AppTheme.errorRed),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _selectDateTime,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? AppTheme.secondaryGrayLight
                  : const Color(0xFF374151),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: Theme.of(context).brightness == Brightness.light
                    ? AppTheme.mediumGray
                    : const Color(0xFF4B5563),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 18),
                const SizedBox(width: 12),
                Text(
                  _selectedDateTime == null
                      ? 'dd/mm/yyyy --:-- --'
                      : DateFormat(
                          'dd/MM/yyyy HH:mm',
                        ).format(_selectedDateTime!),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
