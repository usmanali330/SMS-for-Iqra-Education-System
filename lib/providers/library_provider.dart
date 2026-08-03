import 'package:flutter/material.dart';
import '../models/models.dart';
import '../repositories/library_repository.dart';

class LibraryProvider with ChangeNotifier {
  final LibraryRepository _repository = LibraryRepository();
  
  List<LibraryBook> _books = [];
  List<BookIssue> _issues = [];
  List<BookIssue> _history = [];
  bool _isLoading = false;

  List<LibraryBook> get books => _books;
  List<BookIssue> get issues => _issues;
  List<BookIssue> get history => _history;
  bool get isLoading => _isLoading;

  Future<void> fetchBooks({String? search, String? category}) async {
    _isLoading = true;
    notifyListeners();
    _books = await _repository.getAllBooks(search: search, category: category);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addBook(LibraryBook book) async {
    final id = await _repository.insertBook(book);
    if (id != 0) {
      await fetchBooks();
      return true;
    }
    return false;
  }

  Future<bool> updateBook(LibraryBook book) async {
    final count = await _repository.updateBook(book);
    if (count > 0) {
      await fetchBooks();
      return true;
    }
    return false;
  }

  Future<bool> deleteBook(String id) async {
    final count = await _repository.deleteBook(id);
    if (count > 0) {
      await fetchBooks();
      return true;
    }
    return false;
  }

  Future<void> fetchActiveIssues() async {
    _isLoading = true;
    notifyListeners();
    _issues = await _repository.getActiveIssues();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchHistory() async {
    _isLoading = true;
    notifyListeners();
    _history = await _repository.getIssueHistory();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> issueBook(BookIssue issue) async {
    final id = await _repository.issueBook(issue);
    if (id != 0) {
      await fetchActiveIssues();
      return true;
    }
    return false;
  }

  Future<bool> returnBook(String issueId) async {
    final id = await _repository.returnBook(issueId);
    if (id != 0) {
      await fetchActiveIssues();
      return true;
    }
    return false;
  }

  void clear() {
    _books = [];
    _issues = [];
    _history = [];
    _isLoading = false;
    notifyListeners();
  }
}
