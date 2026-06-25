import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../themes/app_theme.dart';
import '../utils/utils.dart';

/// Dashboard Reminder Widget
/// 
/// Displays reminders on dashboard with:
/// - Today's reminders
/// - Upcoming reminders
/// - Priority reminders
/// - Quick actions (complete, snooze, delete)
class DashboardReminders extends StatelessWidget {
  final int? maxItems;

  const DashboardReminders({
    super.key,
    this.maxItems = 5,
  });

  @override
  Widget build(BuildContext context) {
    final reminderProvider = context.watch<ReminderProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = userProvider.currentUser;

    // Filter reminders for current user
    final allReminders = reminderProvider.reminders;
    final userReminders = _filterRemindersForUser(allReminders, user);

    final todayReminders = userReminders.where((r) {
      if (r.isCompleted) return false;
      try {
        final date = DateTime.parse(r.reminderDate);
        final today = DateTime.now();
        return date.year == today.year &&
               date.month == today.month &&
               date.day == today.day;
      } catch (e) {
        return false;
      }
    }).take(maxItems!).toList();

    final upcomingReminders = userReminders.where((r) {
      if (r.isCompleted) return false;
      try {
        final date = DateTime.parse(r.reminderDate);
        return date.isAfter(DateTime.now());
      } catch (e) {
        return false;
      }
    }).take(maxItems!).toList();

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notifications_active,
                      color: AppTheme.primaryBlue,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Reminders',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => _navigateToReminders(context),
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Today's Reminders
            if (todayReminders.isNotEmpty) ...[
              _buildSectionHeader(context, 'Today', AppTheme.warning),
              ...todayReminders.map((reminder) => _buildReminderCard(
                    context,
                    reminder,
                    reminderProvider,
                  )),
              const SizedBox(height: 16),
            ],

            // Upcoming Reminders
            if (upcomingReminders.isNotEmpty) ...[
              _buildSectionHeader(context, 'Upcoming', AppTheme.success),
              ...upcomingReminders.take(3).map((reminder) => _buildReminderCard(
                    context,
                    reminder,
                    reminderProvider,
                  )),
            ],

            // Empty state
            if (todayReminders.isEmpty && upcomingReminders.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available,
                        size: 64,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No upcoming reminders',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Reminder> _filterRemindersForUser(List<Reminder> reminders, dynamic user) {
    if (user == null) return [];
    
    return reminders.where((r) {
      // Show reminders assigned to 'All' or current user's role
      // Fixed: Use reminderType instead of assignedUser
      return r.reminderType == 'All' || 
             r.reminderType == user.role ||
             r.assignedUser == user.name ||
             r.assignedUser == 'All';
    }).toList();
  }

  Widget _buildSectionHeader(BuildContext context, String title, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard(
    BuildContext context,
    Reminder reminder,
    ReminderProvider provider,
  ) {
    final priorityColor = _getPriorityColor(reminder.priority);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 40,
                  decoration: BoxDecoration(
                    color: priorityColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (reminder.description.isNotEmpty)
                        Text(
                          reminder.description,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  _formatDate(reminder.reminderDate),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  reminder.reminderTime,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const Spacer(),
                // Quick actions
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (value) => _handleAction(
                        context,
                        value,
                        reminder,
                        provider,
                      ),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'complete',
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Text('Complete'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'snooze',
                      child: Row(
                        children: [
                          Icon(Icons.snooze, color: Colors.orange),
                          SizedBox(width: 8),
                          Text('Snooze'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
      case 'urgent':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final today = DateTime.now();
      final tomorrow = today.add(const Duration(days: 1));

      if (date.year == today.year &&
          date.month == today.month &&
          date.day == today.day) {
        return 'Today';
      } else if (date.year == tomorrow.year &&
                 date.month == tomorrow.month &&
                 date.day == tomorrow.day) {
        return 'Tomorrow';
      } else {
        return DateFormat('MMM dd').format(date);
      }
    } catch (e) {
      return dateStr;
    }
  }

  void _handleAction(
    BuildContext context,
    String action,
    Reminder reminder,
    ReminderProvider provider,
  ) {
    switch (action) {
      case 'complete':
        provider.markAsCompleted(reminder.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder marked as complete')),
        );
        break;
      case 'snooze':
        provider.snoozeReminder(reminder.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder snoozed to tomorrow')),
        );
        break;
      case 'delete':
        _showDeleteConfirmation(context, provider, reminder);
        break;
    }
  }

  void _showDeleteConfirmation(
    BuildContext context,
    ReminderProvider provider,
    Reminder reminder,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Reminder'),
        content: const Text('Are you sure you want to delete this reminder?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteReminder(reminder.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reminder deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _navigateToReminders(BuildContext context) {
    Navigator.pushNamed(context, '/reminders');
  }
}

/// Reminder Count Badge for App Bar
class ReminderBadge extends StatelessWidget {
  const ReminderBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final reminderProvider = context.watch<ReminderProvider>();
    final pendingCount = reminderProvider.pendingReminders.length;

    if (pendingCount == 0) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.warning,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.notifications_active, size: 16, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '$pendingCount',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
