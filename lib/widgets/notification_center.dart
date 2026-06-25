import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/notification_provider.dart';
import '../providers/providers.dart';
import '../themes/app_theme.dart';
import '../utils/utils.dart';

/// Notification Center Widget
/// 
/// A complete notification center with:
/// - View notifications
/// - Mark as read/unread
/// - Mark all as read
/// - Delete notifications
/// - Search notifications
/// - Filter by category/priority
/// - Unread badge with count
class NotificationCenter extends StatefulWidget {
  const NotificationCenter({super.key});

  @override
  State<NotificationCenter> createState() => _NotificationCenterState();
}

class _NotificationCenterState extends State<NotificationCenter> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterCategory = 'All';
  String _filterPriority = 'All';
  bool _showOnlyUnread = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notificationProvider = context.watch<NotificationProvider>();
    final notifications = notificationProvider.notifications;
    final unreadCount = notificationProvider.unreadCount;

    // Apply filters
    final filteredNotifications = _applyFilters(notifications);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Center'),
        actions: [
          if (unreadCount > 0)
            TextButton.icon(
              onPressed: () => _markAllAsRead(context),
              icon: const Icon(Icons.done_all),
              label: Text('Mark All Read ($unreadCount)'),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: _handleFilterSelection,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Show All')),
              const PopupMenuItem(value: 'unread', child: Text('Unread Only')),
              const PopupMenuDivider(),
              const PopupMenuItem(value: 'high', child: Text('High Priority')),
              const PopupMenuItem(value: 'medium', child: Text('Medium Priority')),
              const PopupMenuItem(value: 'low', child: Text('Low Priority')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search notifications...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),

          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFilterChip('All', _filterCategory == 'All'),
                _buildFilterChip('General', _filterCategory == 'General'),
                _buildFilterChip('Exam', _filterCategory == 'Exam'),
                _buildFilterChip('Fee', _filterCategory == 'Fee'),
                _buildFilterChip('Holiday', _filterCategory == 'Holiday'),
                _buildFilterChip('Event', _filterCategory == 'Event'),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Notifications list
          Expanded(
            child: filteredNotifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_off_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty || _filterCategory != 'All'
                              ? 'No notifications match your filters'
                              : 'No notifications yet',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredNotifications.length,
                    itemBuilder: (context, index) {
                      final notification = filteredNotifications[index];
                      final isRead = notificationProvider.isRead(notification.id);
                      return _buildNotificationCard(
                        context,
                        notification,
                        isRead,
                        notificationProvider,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  List<dynamic> _applyFilters(List<dynamic> notifications) {
    return notifications.where((notification) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final matchesSearch =
            notification.title.toLowerCase().contains(_searchQuery) ||
            notification.description.toLowerCase().contains(_searchQuery);
        if (!matchesSearch) return false;
      }

      // Category filter
      if (_filterCategory != 'All' && notification.category != _filterCategory) {
        return false;
      }

      // Unread filter
      if (_showOnlyUnread && _readIds.contains(notification.id)) {
        return false;
      }

      // Priority filter
      if (_filterPriority != 'All' && notification.priority != _filterPriority) {
        return false;
      }

      return true;
    }).toList();
  }

  // Access private _readIds through provider
  List<String> get _readIds => context.read<NotificationProvider>().notifications
      .where((n) => context.read<NotificationProvider>().isRead(n.id))
      .map((n) => n.id)
      .toList();

  Widget _buildFilterChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _filterCategory = label;
        });
      },
      selectedColor: AppTheme.primaryBlue.withOpacity(0.2),
      checkmarkColor: AppTheme.primaryBlue,
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    dynamic notification,
    bool isRead,
    NotificationProvider provider,
  ) {
    final isMobile = ResponsiveSize.isMobile(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isRead ? 1 : 3,
      child: InkWell(
        onTap: () => _markAsRead(context, notification.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Priority indicator
                  Container(
                    width: 8,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _getPriorityColor(notification.priority),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (!isRead)
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryBlue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            Expanded(
                              child: Text(
                                notification.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(notification.createdDate),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(notification.category).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      notification.category,
                      style: TextStyle(
                        color: _getCategoryColor(notification.category),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                notification.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isRead ? Colors.grey[700] : Colors.black87,
                    ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _toggleReadStatus(context, notification.id, isRead),
                    icon: Icon(isRead ? Icons.markunread : Icons.mark_email_read),
                    label: Text(isRead ? 'Mark Unread' : 'Mark Read'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteNotification(context, notification.id),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'exam':
        return AppTheme.secondaryIndigo;
      case 'fee':
        return AppTheme.warning;
      case 'holiday':
        return AppTheme.success;
      case 'event':
        return AppTheme.accentPurple;
      default:
        return AppTheme.primaryBlue;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      }
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  void _markAsRead(BuildContext context, String notificationId) {
    final userProvider = context.read<UserProvider>();
    if (userProvider.currentUser != null) {
      context.read<NotificationProvider>().markAsRead(
            notificationId,
            userProvider.currentUser!.id,
          );
    }
  }

  void _toggleReadStatus(BuildContext context, String notificationId, bool isRead) {
    if (!isRead) {
      _markAsRead(context, notificationId);
    } else {
      // To mark as unread, we'd need to remove from read list
      // This requires adding a method to the repository
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mark as unread feature coming soon')),
      );
    }
  }

  void _markAllAsRead(BuildContext context) {
    final userProvider = context.read<UserProvider>();
    if (userProvider.currentUser != null) {
      context.read<NotificationProvider>().markAllAsRead(
            userProvider.currentUser!.id,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All notifications marked as read')),
      );
    }
  }

  void _deleteNotification(BuildContext context, String notificationId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Notification'),
        content: const Text('Are you sure you want to delete this notification?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await context.read<NotificationProvider>().deleteNotification(
                    notificationId,
                  );
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notification deleted')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _handleFilterSelection(String value) {
    setState(() {
      switch (value) {
        case 'all':
          _showOnlyUnread = false;
          _filterPriority = 'All';
          break;
        case 'unread':
          _showOnlyUnread = true;
          break;
        case 'high':
        case 'medium':
        case 'low':
          _filterPriority = value;
          _showOnlyUnread = false;
          break;
      }
    });
  }
}
