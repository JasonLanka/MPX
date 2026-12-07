import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../services/shelf_storage.dart';

enum ShelfList { wantToRead, finished }

enum ShelfStatus { loading, ready }

@immutable
class ShelfState {
  const ShelfState({
    this.status = ShelfStatus.loading,
    this.wantToRead = const [],
    this.finished = const [],
  });
  final ShelfStatus status;
  final List<Book> wantToRead;
  final List<Book> finished;
}

class ShelfViewModel extends ChangeNotifier {
  ShelfViewModel(this._storage);
  final ShelfStorage _storage;

  ShelfState _state = const ShelfState();
  ShelfState get state => _state;

  bool contains(Book book) =>
      _state.wantToRead.any((b) => b.key == book.key) ||
      _state.finished.any((b) => b.key == book.key);

  Future<void> load() async {
    try {
      final data = await _storage.load();
      _state = ShelfState(
        status: ShelfStatus.ready,
        wantToRead: List.unmodifiable(data.wantToRead),
        finished: List.unmodifiable(data.finished),
      );
    } catch (_) {
      _state = const ShelfState(status: ShelfStatus.ready);
    }
    notifyListeners();
  }

  /// Returns false if the book was already on the shelf.
  Future<bool> add(Book book) async {
    if (contains(book)) return false;
    await _set([book, ..._state.wantToRead], _state.finished);
    return true;
  }

  /// Moves a book to the front of [to]. Also used for undo.
  Future<void> move(Book book, ShelfList to) async {
    final want = _state.wantToRead.where((b) => b.key != book.key).toList();
    final done = _state.finished.where((b) => b.key != book.key).toList();
    if (to == ShelfList.finished) {
      done.insert(0, book);
    } else {
      want.insert(0, book);
    }
    await _set(want, done);
  }

  Future<void> remove(Book book) async {
    await _set(
      _state.wantToRead.where((b) => b.key != book.key).toList(),
      _state.finished.where((b) => b.key != book.key).toList(),
    );
  }

  Future<void> _set(List<Book> want, List<Book> done) async {
    _state = ShelfState(
      status: ShelfStatus.ready,
      wantToRead: List.unmodifiable(want),
      finished: List.unmodifiable(done),
    );
    notifyListeners();
    await _storage.save(want, done);
  }
}