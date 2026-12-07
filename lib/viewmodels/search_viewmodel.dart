import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../services/open_library_service.dart';

enum SearchStatus { idle, loading, success, empty, error }

@immutable
class SearchState {
  const SearchState({
    this.status = SearchStatus.idle,
    this.results = const [],
    this.message,
  });
  final SearchStatus status;
  final List<Book> results;
  final String? message;
}

class SearchViewModel extends ChangeNotifier {
  SearchViewModel(this._service);
  final OpenLibraryService _service;

  SearchState _state = const SearchState();
  SearchState get state => _state;
  int _requestId = 0;

  Future<void> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final id = ++_requestId;
    _emit(const SearchState(status: SearchStatus.loading));
    try {
      final books = await _service.search(q);
      if (id != _requestId) return; // a newer search replaced this one
      _emit(books.isEmpty
          ? SearchState(status: SearchStatus.empty, message: q)
          : SearchState(status: SearchStatus.success, results: books));
    } catch (e) {
      if (id != _requestId) return;
      _emit(SearchState(status: SearchStatus.error, message: e.toString()));
    }
  }

  void _emit(SearchState s) {
    _state = s;
    notifyListeners();
  }
}