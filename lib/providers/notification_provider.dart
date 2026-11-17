import 'package:flutter/material.dart';
import '../models/models.dart';
import '../repositories/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repository = NotificationRepository();
  List<AppNotification> _notifications = [];
  List<String> _readIds = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 1;
  int _totalNotifications = 0;
  bool _hasMore = true;
  String? _activeUserId;
  String? _activeRole;
  String? _activeClassId;
  bool _showingAll = false;
  static const int _pageSize = 20;

  List<AppNotification> get notifications => _notifications;
  int get unreadCount =>
      _notifications.where((n) => !_readIds.contains(n.id)).length;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get totalNotifications => _totalNotifications;
  bool get hasMore => _hasMore;

  /// Fetch notifications for a specific user with role-based filtering
  Future<void> fetchNotifications(
    int userId, {
    String? role,
    bool refresh = false,
  }) async {
    _activeUserId = userId.toString();
    _activeRole = role;
    _activeClassId = null;
    _showingAll = false;
    if (refresh) {
      _currentPage = 1;
      _notifications = [];
      _hasMore = true;
    }

    _isLoading = _currentPage == 1;
    _error = null;
    notifyListeners();

    try {
      final userIdStr = userId.toString();

      // Fetch read IDs first if refreshing or empty
      if (refresh || _readIds.isEmpty) {
        _readIds = await _repository.getReadNotificationIds(userIdStr);
      }

      final result = await _repository.getNotificationsForUser(
        userIdStr,
        role: role,
        limit: _pageSize,
        offset: (_currentPage - 1) * _pageSize,
      );

      if (refresh) {
        _notifications = result;
      } else {
        _notifications.addAll(result);
      }

      _hasMore = result.length == _pageSize;
      _totalNotifications = await _repository.getTotalNotificationCount(
        userIdStr,
        role: role,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAllNotifications({bool refresh = false}) async {
    _showingAll = true;
    _activeUserId = null;
    _activeRole = null;
    _activeClassId = null;
    if (refresh) {
      _currentPage = 1;
      _notifications = [];
      _hasMore = true;
    }

    _isLoading = _currentPage == 1;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.getAllNotifications(
        limit: _pageSize,
        offset: (_currentPage - 1) * _pageSize,
      );

      if (refresh) {
        _notifications = result;
      } else {
        _notifications.addAll(result);
      }

      _hasMore = result.length == _pageSize;
      _totalNotifications = await _repository.getTotalCount();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreNotifications() async {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    _currentPage++;
    notifyListeners();

    try {
      final result = _showingAll
          ? await _repository.getAllNotifications(
              limit: _pageSize,
              offset: (_currentPage - 1) * _pageSize,
            )
          : await _repository.getNotificationsForUser(
              _activeUserId!,
              role: _activeRole,
              classId: _activeClassId,
              limit: _pageSize,
              offset: (_currentPage - 1) * _pageSize,
            );

      _notifications.addAll(result);
      _hasMore = result.length == _pageSize;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<bool> addNotification(AppNotification notification) async {
    try {
      final rowId = await _repository.insertNotification(notification);
      if (rowId <= 0) return false;
      final persistedNotification = AppNotification(
        id: rowId.toString(),
        title: notification.title,
        description: notification.description,
        category: notification.category,
        targetUsers: notification.targetUsers,
        priority: notification.priority,
        expiryDate: notification.expiryDate,
        createdBy: notification.createdBy,
        createdDate: notification.createdDate,
      );
      _notifications.insert(0, persistedNotification);
      _totalNotifications++;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Mark notification as read by current user
  Future<void> markAsRead(String notificationId, String userId) async {
    try {
      await _repository.markAsRead(notificationId, userId);
      if (!_readIds.contains(notificationId)) {
        _readIds.add(notificationId);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> markAsUnread(String notificationId, String userId) async {
    try {
      await _repository.markAsUnread(notificationId, userId);
      _readIds.remove(notificationId);
      notifyListeners();
    } catch (_) {
      _error = 'Could not update notification status.';
      notifyListeners();
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead(String userId) async {
    try {
      for (final notification in _notifications) {
        if (!_readIds.contains(notification.id)) {
          await _repository.markAsRead(notification.id, userId);
          _readIds.add(notification.id);
        }
      }
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Delete a notification
  Future<bool> deleteNotification(String notificationId) async {
    try {
      await _repository.deleteNotification(notificationId);
      _notifications.removeWhere((n) => n.id == notificationId);
      _readIds.remove(notificationId);
      _totalNotifications = (_totalNotifications > 0)
          ? _totalNotifications - 1
          : 0;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear all notifications (Admin only)
  Future<void> clearAllNotifications() async {
    try {
      for (final notification in _notifications) {
        await _repository.deleteNotification(notification.id);
      }
      _notifications = [];
      _readIds = [];
      _totalNotifications = 0;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchSummary() async {
    try {
      _totalNotifications = await _repository.getTotalCount();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  bool isRead(String notificationId) => _readIds.contains(notificationId);

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clear() {
    _notifications = [];
    _readIds = [];
    _isLoading = false;
    _isLoadingMore = false;
    _error = null;
    _currentPage = 1;
    _totalNotifications = 0;
    _hasMore = true;
    _activeUserId = null;
    _activeRole = null;
    _activeClassId = null;
    _showingAll = false;
    notifyListeners();
  }
}
