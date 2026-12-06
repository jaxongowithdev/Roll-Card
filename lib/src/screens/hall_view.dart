import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'book_page.dart';
import 'piece_page.dart';
import 'search_view.dart';

class HallView extends ConsumerWidget {
  const HallView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final top = MediaQuery.paddingOf(context).top;
    if (data == null) return const SizedBox.expand();

    final programme = data.programme;
    final tempo = data.tempo;

    return ListView(
      padding: EdgeInsets.fromLTRB(22, top + 18, 22, 28),
      children: [
        Row(
          children: [
            Expanded(child: Text('Spoke Card', style: type.display(34))),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => ref.read(hallTabProvider.notifier).state = 2,
              icon: Icon(Icons.star_border, color: type.ink, size: 26),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchView()),
                );
              },
              icon: Icon(Icons.search, color: type.ink, size: 26),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('this week’s ride', style: type.italic(28)),
        const SizedBox(height: 8),
        if (programme.isEmpty)
          Text(
            data.books.isEmpty
                ? 'The rack is clear. Add a bin before the next ride.'
                : 'Nothing is queued this ride.',
            style: type.body(16),
          )
        else
          for (final piece in programme)
            PieceTile(
              piece: piece,
              caption: pieceCaption(piece, data.bookById(piece.bookId)),
              onTap: () => _openPiece(context, piece),
            ),
        const SectionLabel('THE RACKS'),
        if (data.books.isEmpty) ...[
          Text('No parts on the rack yet.', style: type.body(16)),
          const SizedBox(height: 4),
          Text(
            'Chain. Brake. Wheel.',
            style: type.body(16),
          ),
        ] else
          for (final book in data.books)
            _BookLine(
              book: book,
              count: data.piecesIn(book.id).length,
              onTap: () => _openBook(context, book.id),
            ),
        ScriptLink('+ new rack', onTap: () => _newBook(context)),
        CenterAction('log a part >', onTap: () => _filePiece(context)),
        const SectionLabel('IN THE SHOP'),
        if (tempo.isEmpty)
          Text(
            'Mark a part Worn when the tread is gone — replace it before Saturday.',
            style: type.italic(18),
          )
        else
          for (final piece in tempo)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => _openPiece(context, piece),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(piece.title, style: type.display(22)),
                    Text(
                      piece.note.isEmpty
                          ? piece.mark.label
                          : '${piece.mark.label} — ${piece.note}',
                      style: type.italic(18),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  void _newBook(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const BookEditor()));
  }

  void _filePiece(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const PieceEditor()));
  }

  void _openBook(BuildContext context, String id) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetail(bookId: id)));
  }

  void _openPiece(BuildContext context, ScorePiece piece) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => PieceEditor(piece: piece)));
  }
}

class _BookLine extends StatelessWidget {
  const _BookLine({required this.book, required this.count, required this.onTap});

  final PracticeBook book;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final pieces = count == 1 ? '1 part' : '$count parts';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(book.title, style: type.display(22)),
            Text('${book.kind.label} · $pieces', style: type.body(14, color: type.muted)),
          ],
        ),
      ),
    );
  }
}
