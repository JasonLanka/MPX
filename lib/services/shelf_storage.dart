import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';

class ShelfData {
  const ShelfData({this.wantToRead = const [], this.finished = const []});
  final List<Book> wantToRead;
  final List<Book> finished;
}

class ShelfStorage {
  static const _wantKey = 'want_to_read';
  static const _finishedKey = 'finished';

  Future<ShelfData> load() async {
    final prefs = await SharedPreferences.getInstance();
    return ShelfData(
      wantToRead: _decode(prefs.getString(_wantKey)),
      finished: _decode(prefs.getString(_finishedKey)),
    );
  }

  Future<void> save(List<Book> wantToRead, List<Book> finished) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_wantKey, _encode(wantToRead));
    await prefs.setString(_finishedKey, _encode(finished));
  }

  String _encode(List<Book> books) =>
      jsonEncode(books.map((b) => b.toJson()).toList());

  List<Book> _decode(String? raw) {
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Book.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}