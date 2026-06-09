import 'package:flutter/material.dart';
import '../models/notice_model.dart';
import '../repositories/notice_repository.dart';

class NoticeProvider with ChangeNotifier {
  final NoticeRepository _repository = NoticeRepository();
  
  List<NoticeModel> _notices = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NoticeModel> get notices => _notices;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchNotices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _notices = await _repository.getAllNotices();
    } catch (e) {
      _errorMessage = "Failed to fetch notices: \$e";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addNotice(NoticeModel notice) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertNotice(notice);
      await fetchNotices();
      return true;
    } catch (e) {
      _errorMessage = "Failed to add notice: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteNotice(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.deleteNotice(id);
      await fetchNotices();
      return true;
    } catch (e) {
      _errorMessage = "Failed to delete notice: \$e";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
