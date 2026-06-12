import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';
import '../utils/pagination.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationRepository _repository = NotificationRepository();
  final PaginationState _pagination = PaginationState();

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _userIdFilter;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  int get totalNotifications => _pagination.totalCount;

  Future<void> fetchSummary() async {
    try {
      _pagination.setTotal(await _repository.getNotificationCount(userId: _userIdFilter));
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load notification summary: $e';
      notifyListeners();
    }
  }

  Future<void> fetchAllNotifications({bool refresh = true}) async {
    _userIdFilter = null;
    await _fetchPage(refresh: refresh);
  }

  Future<void> fetchNotifications(int userId, {bool refresh = true}) async {
    _userIdFilter = userId;
    await _fetchPage(refresh: refresh);
  }

  Future<void> _fetchPage({bool refresh = true}) async {
    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _notifications = [];
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final page = await _repository.getNotificationsPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        userId: _userIdFilter,
      );
      _notifications = refresh ? page : [..._notifications, ...page];
      _pagination.appendPage(page.length);
      _pagination.setTotal(
        await _repository.getNotificationCount(userId: _userIdFilter),
      );
    } catch (e) {
      _errorMessage = 'Failed to fetch notifications: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreNotifications() async {
    if (_isLoading || _pagination.isLoadingMore || !_pagination.hasMore) return;
    _pagination.isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _repository.getNotificationsPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
        userId: _userIdFilter,
      );
      _notifications = [..._notifications, ...page];
      _pagination.appendPage(page.length);
    } catch (e) {
      _errorMessage = 'Failed to load more notifications: $e';
    } finally {
      _pagination.isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<bool> addNotification(NotificationModel notification) async {
    try {
      await _repository.insertNotification(notification);
      await fetchAllNotifications(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add notification: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _repository.markAsRead(id);
      final index = _notifications.indexWhere((element) => element.id == id);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: 1);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to mark as read: $e';
    }
  }
}
