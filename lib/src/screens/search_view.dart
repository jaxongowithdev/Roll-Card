import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'book_page.dart';
import 'piece_page.dart';

class SearchView extends ConsumerStatefulWidget {
  const SearchView({super.key});

  @override
  ConsumerState<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends ConsumerState<SearchView> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool _hit(String query, List<String> fields) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return false;
    return fields.any((field) => field.toLowerCase().contains(needle));
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final query = _query.text;
    final books = data?.books ?? const <PracticeBook>[];
    final pieces = data?.pieces ?? const <ScorePiece>[];
    final foundBooks = books
        .where((book) => _hit(query, [book.title, book.note, book.kind.label]))
        .toList();
    final foundPieces = pieces.where((piece) {
      final book = data?.bookById(piece.bookId);
      return _hit(query, [
        piece.title,
        piece.composer,
        piece.movement,
        piece.note,
        book?.title ?? '',
      ]);
    }).toList();
    final searching = query.trim().isNotEmpty;

    return StaffScaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 18, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back, color: type.ink),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _query,
                      autofocus: true,
                      style: type.body(18),
                      cursorColor: type.wine,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'A part, a rack, a size',
                        hintStyle: type.italic(20, color: type.muted),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 32),
                children: [
                  if (!searching)
                    Text(
                      'Find a part before the ride.',
                      style: type.italic(22),
                    )
                  else if (foundBooks.isEmpty && foundPieces.isEmpty)
                    Text(
                      'Nothing on the rack under that name.',
                      style: type.italic(22),
                    )
                  else ...[
                    if (foundBooks.isNotEmpty) ...[
                      const SectionLabel('THE RACKS'),
                      for (final book in foundBooks)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(book.title, style: type.display(22)),
                          subtitle: Text(book.kind.label, style: type.body(14, color: type.muted)),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => BookDetail(bookId: book.id)),
                            );
                          },
                        ),
                    ],
                    if (foundPieces.isNotEmpty) ...[
                      const SectionLabel('THE PARTS'),
                      for (final piece in foundPieces)
                        PieceTile(
                          piece: piece,
                          caption: pieceCaption(piece, data?.bookById(piece.bookId)),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => PieceEditor(piece: piece)),
                            );
                          },
                        ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
