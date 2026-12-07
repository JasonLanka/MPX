import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../viewmodels/shelf_viewmodel.dart';
import 'detail_screen.dart';
import 'widgets/book_card.dart';
import 'widgets/state_views.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shelf = context.watch<ShelfViewModel>().state;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My shelf'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Want to read (${shelf.wantToRead.length})'),
              Tab(text: 'Finished (${shelf.finished.length})'),
            ],
          ),
        ),
        body: shelf.status == ShelfStatus.loading
            ? const LoadingView()
            : TabBarView(
                // Tap the tabs to switch. Swiping the page would fight
                // with the swipe-to-dismiss gestures on the cards.
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _ShelfList(list: ShelfList.wantToRead, books: shelf.wantToRead),
                  _ShelfList(list: ShelfList.finished, books: shelf.finished),
                ],
              ),
      ),
    );
  }
}

class _ShelfList extends StatelessWidget {
  const _ShelfList({required this.list, required this.books});
  final ShelfList list;
  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return list == ShelfList.wantToRead
          ? const MessageView(
              icon: Icons.bookmark_border,
              title: 'Nothing to read yet',
              subtitle: 'Swipe a book right on the Search tab to save it here.',
            )
          : const MessageView(
              icon: Icons.check_circle_outline,
              title: 'No finished books yet',
              subtitle: 'Swipe a book right on Want to read when you finish it.',
            );
    }
    return ResponsiveBookList(
      itemCount: books.length,
      itemBuilder: (context, i) =>
          _ShelfTile(book: books[i], index: i, list: list),
    );
  }
}

class _ShelfTile extends StatelessWidget {
  const _ShelfTile({required this.book, required this.index, required this.list});
  final Book book;
  final int index;
  final ShelfList list;

  void _onDismissed(BuildContext context, DismissDirection direction) {
    final shelf = context.read<ShelfViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final String message;
    if (direction == DismissDirection.startToEnd) {
      final to = list == ShelfList.wantToRead
          ? ShelfList.finished
          : ShelfList.wantToRead;
      shelf.move(book, to);
      message = to == ShelfList.finished
          ? 'Marked "${book.title}" as finished'
          : 'Moved "${book.title}" back to Want to read';
    } else {
      shelf.remove(book);
      message = 'Removed "${book.title}"';
    }
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(message),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => shelf.move(book, list),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isWant = list == ShelfList.wantToRead;
    final heroTag = '${list.name}-${book.key}';

    return StaggeredEntrance(
      key: ValueKey('entrance-$heroTag'),
      index: index,
      child: Dismissible(
        key: ValueKey(heroTag),
        background: SwipeBackground(
          color: isWant ? Colors.green.shade800 : Colors.indigo.shade700,
          icon: isWant ? Icons.check : Icons.undo,
          label: isWant ? 'Finished' : 'Want to read',
          alignment: Alignment.centerLeft,
        ),
        secondaryBackground: SwipeBackground(
          color: Colors.red.shade700,
          icon: Icons.delete_outline,
          label: 'Remove',
          alignment: Alignment.centerRight,
        ),
        onDismissed: (direction) => _onDismissed(context, direction),
        child: BookCard(
          book: book,
          heroTag: heroTag,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => DetailScreen(book: book, heroTag: heroTag),
            ),
          ),
        ),
      ),
    );
  }
}