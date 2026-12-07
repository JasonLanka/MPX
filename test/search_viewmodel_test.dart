import 'package:flutter_test/flutter_test.dart';
import 'package:shelf_app/models/book.dart';
import 'package:shelf_app/viewmodels/search_viewmodel.dart';
import 'fakes.dart';

const _dune = Book(key: '/works/OL1W', title: 'Dune', authors: ['Frank Herbert']);

void main() {
  test('search goes loading then success', () async {
    final vm = SearchViewModel(FakeService((_) async => [_dune]));
    final statuses = <SearchStatus>[];
    vm.addListener(() => statuses.add(vm.state.status));

    await vm.search('dune');

    expect(statuses, [SearchStatus.loading, SearchStatus.success]);
    expect(vm.state.results.single.title, 'Dune');
  });

  test('search goes loading then empty when nothing matches', () async {
    final vm = SearchViewModel(FakeService((_) async => []));
    final statuses = <SearchStatus>[];
    vm.addListener(() => statuses.add(vm.state.status));

    await vm.search('qqqzzz');

    expect(statuses, [SearchStatus.loading, SearchStatus.empty]);
  });

  test('search goes loading then error when the service throws', () async {
    final vm = SearchViewModel(FakeService((_) async => throw Exception('boom')));
    final statuses = <SearchStatus>[];
    vm.addListener(() => statuses.add(vm.state.status));

    await vm.search('dune');

    expect(statuses, [SearchStatus.loading, SearchStatus.error]);
  });
}