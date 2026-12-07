import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/book.dart';

// Top-level so compute() can run it on a background isolate.
List<Book> _parseBooks(String body) {
  final json = jsonDecode(body) as Map<String, dynamic>;
  return (json['docs'] as List)
      .map((d) => Book.fromSearchJson(d as Map<String, dynamic>))
      .toList();
}

class OpenLibraryService {
  OpenLibraryService([http.Client? client]) : _client = client ?? http.Client();
  final http.Client _client;

  Future<List<Book>> search(String query) async {
    final uri = Uri.https('openlibrary.org', '/search.json', {
      'q': query,
      'limit': '30',
      'fields': 'key,title,author_name,first_publish_year,cover_i',
    });
    final res = await _client
        .get(uri, headers: {'User-Agent': 'ShelfApp/1.0 (student project)'})
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Server returned ${res.statusCode}');
    }
    return compute(_parseBooks, res.body);
  }
}