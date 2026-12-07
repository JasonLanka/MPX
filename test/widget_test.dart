import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shelf_app/models/book.dart';
import 'package:shelf_app/viewmodels/search_viewmodel.dart';
import 'package:shelf_app/viewmodels/shelf_viewmodel.dart';
import 'package:shelf_app/views/search_screen.dart';
import 'package:shelf_app/views/shelf_screen.dart';
import 'package:shelf_app/views/widgets/book_card.dart';
import 'package:shelf_app/views/widgets/state_views.dart';
import 'fakes.dart';

const _dune = Book(key: '/works/OL1W', title: 'Dune', authors: ['Frank Herbert']);

void main() {
  testWidgets('BookCard shows the title and author', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BookCard(book: _dune, heroTag: 'test')),
    ));

    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Frank Herbert'), findsOneWidget);
  });

  testWidgets('search screen shows the error view with Retry', (tester) async {
    final vm = SearchViewModel(FakeService((_) async => throw Exception('boom')));
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: vm,
      child: const MaterialApp(home: SearchScreen()),
    ));

    await tester.runAsync(() => vm.search('dune'));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('empty shelf shows the empty message', (tester) async {
    final vm = ShelfViewModel(FakeStorage());
    await tester.runAsync(() => vm.load());

    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: vm,
      child: const MaterialApp(home: ShelfScreen()),
    ));

    expect(find.text('Nothing to read yet'), findsOneWidget);
    expect(find.byType(MessageView), findsOneWidget);
  });
}