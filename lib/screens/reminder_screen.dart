import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../../providers/providers.dart';
import '../themes/app_tokens.dart';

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
  Reminder? _editingReminder;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReminders();
    });
  }

  Future<void> _loadReminders() async {
    if (!mounted) return;
    try {
      // Load the shared reminder stream; filter it by role/recipient in the UI.
      await context.read<ReminderProvider>().loadReminders();
    } catch (e) {
      debugPrint('Error loading reminders: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not load reminders. Please try again.')));
      }
    }
  }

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

  Future<void> _saveReminder() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a reminder date and time')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = context.read<UserProvider>().currentUser;

      final reminder = Reminder(
        id:
            _editingReminder?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _messageController.text.trim(),
        reminderDate: _selectedDateTime!.toIso8601String().split('T')[0],
        reminderTime:
            '${_selectedDateTime!.hour.toString().padLeft(2, '0')}:${_selectedDateTime!.minute.toString().padLeft(2, '0')}',
        reminderType: _selectedTarget,
        priority: _editingReminder?.priority ?? 'Medium',
        assignedUser: _editingReminder?.assignedUser ?? user?.name ?? 'Admin',
        isCompleted: _editingReminder?.isCompleted ?? false,
        createdAt: _editingReminder?.createdAt ?? DateTime.now(),
      );

      if (_editingReminder == null) {
        await context.read<ReminderProvider>().addReminder(reminder);
      } else {
        await context.read<ReminderProvider>().updateReminder(reminder);
      }

      if (!mounted) return;

      // Reset form
      _titleController.clear();
      _messageController.clear();
      _selectedTarget = 'All';
      _selectedDateTime = null;
      _editingReminder = null;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder saved successfully!')),
      );

      // Reload reminders
      await _loadReminders();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not save reminder. Please try again.')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
            showBackButton: true,
            onBackTap: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushReplacementNamed('/');
              }
            },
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
                      AdaptiveFormGrid(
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
                        label: _editingReminder == null
                            ? 'Add Reminder'
                            : 'Update Reminder',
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
                      // Fixed: Check reminderType (used when saving) instead of assignedUser
                      return r.reminderType == 'All' ||
                          r.reminderType == user?.role ||
                          r.assignedUser == 'All' ||
                          r.assignedUser == user?.name;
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
                  final theme = Theme.of(context);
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
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTokens.space12,
                                  vertical: AppTokens.space4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(AppTokens.radius16),
                                ),
                                child: Text(
                                  reminder.assignedUser,
                                  style: TextStyle(
                                    color: theme.colorScheme.primary,
                                    fontSize: AppTokens.font12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              PopupMenuButton<String>(
                                tooltip: 'Reminder actions',
                                onSelected: (action) async {
                                  final provider = context
                                      .read<ReminderProvider>();
                                  if (action == 'edit') {
                                    _startEditing(reminder);
                                  } else if (action == 'complete') {
                                    await provider.markAsCompleted(reminder.id);
                                  } else if (action == 'snooze') {
                                    await provider.snoozeReminder(reminder.id);
                                  } else if (action == 'delete') {
                                    await provider.deleteReminder(reminder.id);
                                  }
                                },
                                itemBuilder: (context) => [
                                  if (isAdmin)
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                  if (!reminder.isCompleted)
                                    const PopupMenuItem(
                                      value: 'complete',
                                      child: Text('Mark complete'),
                                    ),
                                  if (!reminder.isCompleted)
                                    const PopupMenuItem(
                                      value: 'snooze',
                                      child: Text('Snooze one day'),
                                    ),
                                  if (isAdmin)
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Text('Delete'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppTokens.space8),
                          Text(
                            reminder.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppTokens.space12),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: AppTokens.space8),
                              Text(
                                'Remind at: ${reminder.reminderDate} ${reminder.reminderTime}',
                                style: TextStyle(
                                  color: theme.colorScheme.primary,
                                  fontSize: AppTokens.font12,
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(text: 'Remind At', style: theme.textTheme.labelLarge),
              TextSpan(
                text: ' *',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        GestureDetector(
          onTap: _selectDateTime,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
            decoration: BoxDecoration(
              color:
                  theme.inputDecorationTheme.fillColor ??
                  theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppTokens.space12),
                Text(
                  _selectedDateTime == null
                      ? 'dd/mm/yyyy --:-- --'
                      : DateFormat(
                          'dd/MM/yyyy HH:mm',
                        ).format(_selectedDateTime!),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _startEditing(Reminder reminder) {
    final date = DateTime.tryParse(reminder.reminderDate);
    final timeParts = reminder.reminderTime.split(':');
    setState(() {
      _editingReminder = reminder;
      _titleController.text = reminder.title;
      _messageController.text = reminder.description;
      _selectedTarget = reminder.reminderType;
      if (date != null) {
        _selectedDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          timeParts.isNotEmpty ? int.tryParse(timeParts[0]) ?? 0 : 0,
          timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0,
        );
      }
    });
  }
}
