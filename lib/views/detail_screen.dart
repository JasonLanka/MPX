import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../viewmodels/shelf_viewmodel.dart';
import 'widgets/book_card.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.book, required this.heroTag});
  final Book book;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final shelf = context.watch<ShelfViewModel>();
    final onWant = shelf.state.wantToRead.any((b) => b.key == book.key);
    final onFinished = shelf.state.finished.any((b) => b.key == book.key);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: Hero(
                  tag: heroTag,
                  child: BookCover(book: book, width: 180, height: 270),
                ),
              ),
              const SizedBox(height: 24),
              Text(book.title,
                  style: text.headlineSmall, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                book.authors.isEmpty ? 'Unknown author' : book.authors.join(', '),
                style: text.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (book.year != null) ...[
                const SizedBox(height: 4),
                Text('First published ${book.year}',
                    style: text.bodyMedium, textAlign: TextAlign.center),
              ],
              const SizedBox(height: 32),
              if (!onWant && !onFinished)
                FilledButton.icon(
                  onPressed: () => shelf.add(book),
                  icon: const Icon(Icons.bookmark_add),
                  label: const Text('Add to Want to read'),
                ),
              if (onWant)
                FilledButton.icon(
                  onPressed: () => shelf.move(book, ShelfList.finished),
                  icon: const Icon(Icons.check),
                  label: const Text('Mark as finished'),
                ),
              if (onFinished)
                FilledButton.tonalIcon(
                  onPressed: () => shelf.move(book, ShelfList.wantToRead),
                  icon: const Icon(Icons.undo),
                  label: const Text('Move back to Want to read'),
                ),
              if (onWant || onFinished) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => shelf.remove(book),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remove from shelf'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}