import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationRepository _repository = NotificationRepository();
  
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAllNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _notifications = await _repository.getAllNotifications();
    } catch (e) {
      _errorMessage = 'Failed to fetch notifications: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addNotification(NotificationModel notification) async {
    try {
      await _repository.insertNotification(notification);
      await fetchAllNotifications();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add notification: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchNotifications(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _notifications = await _repository.getNotificationsByUser(userId);
    } catch (e) {
      _errorMessage = 'Failed to fetch notifications: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _repository.markAsRead(id);
      int index = _notifications.indexWhere((element) => element.id == id);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(isRead: 1);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to mark as read: $e';
    }
  }
}
