import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../viewmodels/search_viewmodel.dart';
import '../viewmodels/shelf_viewmodel.dart';
import 'detail_screen.dart';
import 'widgets/book_card.dart';
import 'widgets/state_views.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<SearchViewModel>().search(_controller.text);
  }

  Widget _buildBody(SearchState state) {
    switch (state.status) {
      case SearchStatus.idle:
        return const MessageView(
          key: ValueKey('idle'),
          icon: Icons.menu_book_outlined,
          title: 'Find your next book',
          subtitle: 'Search Open Library, then swipe a result right to save it.',
        );
      case SearchStatus.loading:
        return const LoadingView(key: ValueKey('loading'));
      case SearchStatus.empty:
        return MessageView(
          key: const ValueKey('empty'),
          icon: Icons.search_off,
          title: 'No results',
          subtitle: 'Nothing found for "${state.message}". Try another search.',
        );
      case SearchStatus.error:
        return MessageView(
          key: const ValueKey('error'),
          icon: Icons.wifi_off,
          title: 'Something went wrong',
          subtitle: 'Check your connection and try again.',
          actionLabel: 'Retry',
          onAction: _submit,
        );
      case SearchStatus.success:
        return _ResultsView(
            key: const ValueKey('results'), books: state.results);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SearchViewModel>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Search books')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: 'Title, author, or topic',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _submit,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _buildBody(state),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({super.key, required this.books});
  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBookList(
      itemCount: books.length,
      itemBuilder: (context, i) => _ResultTile(book: books[i], index: i),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.book, required this.index});
  final Book book;
  final int index;

  @override
  Widget build(BuildContext context) {
    final onShelf =
        context.select<ShelfViewModel, bool>((vm) => vm.contains(book));
    final heroTag = 'search-${book.key}';

    return StaggeredEntrance(
      key: ValueKey('entrance-$heroTag'),
      index: index,
      child: Dismissible(
        key: ValueKey(heroTag),
        direction: DismissDirection.startToEnd,
        background: SwipeBackground(
          color: Colors.indigo.shade700,
          icon: Icons.bookmark_add,
          label: 'Want to read',
          alignment: Alignment.centerLeft,
        ),
        confirmDismiss: (_) async {
          final shelf = context.read<ShelfViewModel>();
          final messenger = ScaffoldMessenger.of(context);
          final added = await shelf.add(book);
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(SnackBar(
            content: Text(added
                ? 'Added "${book.title}" to Want to read'
                : 'Already on your shelf'),
          ));
          return false; // snap back, the result stays in the list
        },
        child: BookCard(
          book: book,
          heroTag: heroTag,
          trailing: onShelf
              ? Icon(Icons.bookmark,
                  color: Theme.of(context).colorScheme.primary)
              : null,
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