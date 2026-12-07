import 'package:shelf_app/models/book.dart';
import 'package:shelf_app/services/open_library_service.dart';
import 'package:shelf_app/services/shelf_storage.dart';

class FakeService implements OpenLibraryService {
  FakeService(this.handler);
  final Future<List<Book>> Function(String query) handler;

  @override
  Future<List<Book>> search(String query) => handler(query);
}

class FakeStorage implements ShelfStorage {
  @override
  Future<ShelfData> load() async => const ShelfData();

  @override
  Future<void> save(List<Book> wantToRead, List<Book> finished) async {}
}