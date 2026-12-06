import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'book_page.dart';

class BooksView extends ConsumerWidget {
  const BooksView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final filter = ref.watch(bookFilterProvider);
    final type = HallType.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final books = (data?.books ?? const <PracticeBook>[])
        .where((book) => filter == null || book.kind == filter)
        .toList();

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(22, top + 18, 8, 0),
          child: Row(
            children: [
              Expanded(child: Text('Racks', style: type.display(34))),
              PopupMenuButton<BookKind?>(
                icon: Icon(Icons.more_horiz, color: type.ink),
                color: type.paper,
                onSelected: (kind) => ref.read(bookFilterProvider.notifier).state = kind,
                itemBuilder: (context) => [
                  _filterItem(context, null, 'All racks', filter),
                  for (final kind in BookKind.values)
                    _filterItem(context, kind, kind.label, filter),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: books.isEmpty
              ? EmptyStand(
                  title: data == null || data.books.isEmpty
                      ? 'No racks yet'
                      : 'Nothing on this rack',
                  message: data == null || data.books.isEmpty
                      ? 'Start a chain rack, a brake rack, or a wheel rack.'
                      : 'The other racks may still be holding parts.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                  children: [
                    for (final book in books)
                      _StagedBook(
                        book: book,
                        count: data!.piecesIn(book.id).length,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => BookDetail(bookId: book.id)),
                          );
                        },
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  PopupMenuItem<BookKind?> _filterItem(
    BuildContext context,
    BookKind? kind,
    String label,
    BookKind? selected,
  ) {
    final type = HallType.of(context);
    final on = kind == selected;
    return PopupMenuItem(
      value: kind,
      child: Text(label, style: type.body(16, color: on ? type.wine : type.ink)),
    );
  }
}

class _StagedBook extends StatelessWidget {
  const _StagedBook({required this.book, required this.count, required this.onTap});

  final PracticeBook book;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final pieces = count == 1 ? '1 part on the rack' : '$count parts on the rack';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.title, style: type.display(26)),
            const SizedBox(height: 2),
            Text(book.kind.label, style: type.body(15, color: type.wine)),
            Text(pieces, style: type.body(14, color: type.muted)),
          ],
        ),
      ),
    );
  }
}

class BooksFab extends StatelessWidget {
  const BooksFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: HallPalette.wine,
      foregroundColor: Colors.white,
      elevation: 0,
      highlightElevation: 0,
      shape: const CircleBorder(),
      onPressed: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => const BookEditor()));
      },
      child: const Icon(Icons.add, size: 30),
    );
  }
}
