import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'piece_page.dart';

class BookEditor extends ConsumerStatefulWidget {
  const BookEditor({super.key, this.book});

  final PracticeBook? book;

  @override
  ConsumerState<BookEditor> createState() => _BookEditorState();
}

class _BookEditorState extends ConsumerState<BookEditor> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  late BookKind _kind;
  String? _error;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.book?.title ?? '');
    _note = TextEditingController(text: widget.book?.note ?? '');
    _kind = widget.book?.kind ?? BookKind.studio;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Name the rack.');
      return;
    }
    final existing = widget.book;
    if (existing == null) {
      ref.read(hallProvider.notifier).addBook(
            PracticeBook(
              id: newHallId(),
              title: title,
              kind: _kind,
              note: _note.text.trim(),
            ),
          );
    } else {
      ref.read(hallProvider.notifier).updateBook(
            existing.copyWith(title: title, kind: _kind, note: _note.text.trim()),
          );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    final editing = widget.book != null;
    return StaffScaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back, color: type.ink),
              ),
            ),
            Text(editing ? 'Revise the rack' : 'A new rack', style: type.display(34)),
            const SizedBox(height: 8),
            Text(
              editing
                  ? 'The parts stay on this rack.'
                  : 'Chain, brake, or wheel.',
              style: type.body(16, color: type.muted),
            ),
            const SectionLabel('TITLE'),
            HallField(controller: _title, hint: 'Name the rack'),
            if (_error != null)
              Text(_error!, style: type.body(14, color: type.wine)),
            const SectionLabel('WHICH RACK'),
            for (final kind in BookKind.values)
              ChoiceRow(
                label: kind.label,
                selected: _kind == kind,
                onTap: () => setState(() => _kind = kind),
              ),
            const SectionLabel('A NOTE'),
            HallField(
              controller: _note,
              hint: 'Which bike, which ride',
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            CenterAction(editing ? 'save the rack >' : 'save this rack >', onTap: _save),
          ],
        ),
      ),
    );
  }
}

class BookDetail extends ConsumerWidget {
  const BookDetail({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final book = data?.bookById(bookId);
    if (data == null || book == null) {
      return StaffScaffold(
        body: Center(child: Text('This rack has left the shop.', style: type.body(16))),
      );
    }
    final pieces = data.piecesIn(book.id);
    return StaffScaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back, color: type.ink),
              ),
            ),
            Text(book.kind.label.toUpperCase(), style: type.kicker()),
            const SizedBox(height: 8),
            Text(book.title, style: type.display(36)),
            if (book.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(book.note, style: type.italic(20, color: type.muted)),
            ],
            const SectionLabel('THE PARTS'),
            if (pieces.isEmpty)
              Text('No parts on this rack.', style: type.body(16))
            else
              for (final piece in pieces)
                PieceTile(
                  piece: piece,
                  caption: pieceCaption(piece, null),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PieceEditor(piece: piece)),
                    );
                  },
                ),
            CenterAction(
              'log a part >',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => PieceEditor(bookId: book.id)),
                );
              },
            ),
            CenterAction(
              'revise the rack >',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BookEditor(book: book)),
                );
              },
            ),
            Center(
              child: TextButton(
                onPressed: () async {
                  final ok = await confirmHall(
                    context,
                    title: 'Remove the rack',
                    message: '“${book.title}” leaves, and the parts on it leave too.',
                    confirm: 'Remove',
                  );
                  if (!ok || !context.mounted) return;
                  ref.read(hallProvider.notifier).deleteBook(book.id);
                  Navigator.pop(context);
                },
                child: Text(
                  'remove this rack',
                  style: type.body(15, color: type.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
