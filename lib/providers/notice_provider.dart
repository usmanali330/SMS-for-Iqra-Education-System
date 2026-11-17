import 'package:flutter/material.dart';
import '../models/notice_model.dart';
import '../repositories/notice_repository.dart';
import '../utils/pagination.dart';

class NoticeProvider with ChangeNotifier {
  final NoticeRepository _repository = NoticeRepository();
  final PaginationState _pagination = PaginationState();

  List<NoticeModel> _notices = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NoticeModel> get notices => _notices;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _pagination.isLoadingMore;
  bool get hasMore => _pagination.hasMore;
  String? get errorMessage => _errorMessage;
  int get totalNotices => _pagination.totalCount;

  Future<void> fetchSummary() async {
    try {
      _pagination.setTotal(await _repository.getNoticeCount());
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      notifyListeners();
    }
  }

  Future<void> fetchNotices({bool refresh = true}) async {
    if (refresh) {
      _isLoading = true;
      _pagination.reset();
      _notices = [];
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final page = await _repository.getNoticesPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
      );
      _notices = refresh ? page : [..._notices, ...page];
      _pagination.appendPage(page.length);
      _pagination.setTotal(await _repository.getNoticeCount());
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreNotices() async {
    if (_isLoading || _pagination.isLoadingMore || !_pagination.hasMore) return;
    _pagination.isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _repository.getNoticesPage(
        limit: kPageSize,
        offset: _pagination.loadedCount,
      );
      _notices = [..._notices, ...page];
      _pagination.appendPage(page.length);
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
    } finally {
      _pagination.isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<bool> addNotice(NoticeModel notice) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _repository.insertNotice(notice);
      await fetchNotices(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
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
      await fetchNotices(refresh: true);
      return true;
    } catch (e) {
      _errorMessage = 'Could not complete the request. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _notices = [];
    _isLoading = false;
    _errorMessage = null;
    _pagination.reset();
    notifyListeners();
  }
}
