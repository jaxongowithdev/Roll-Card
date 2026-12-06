import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'book_page.dart';

class PieceEditor extends ConsumerStatefulWidget {
  const PieceEditor({super.key, this.piece, this.bookId});

  final ScorePiece? piece;
  final String? bookId;

  @override
  ConsumerState<PieceEditor> createState() => _PieceEditorState();
}

class _PieceEditorState extends ConsumerState<PieceEditor> {
  late final TextEditingController _title;
  late final TextEditingController _composer;
  late final TextEditingController _movement;
  late final TextEditingController _note;
  late String? _bookId;
  late bool _programme;
  late bool _starred;
  late bool _cue;
  late PartMark _mark;
  String? _error;

  @override
  void initState() {
    super.initState();
    final piece = widget.piece;
    _title = TextEditingController(text: piece?.title ?? '');
    _composer = TextEditingController(text: piece?.composer ?? '');
    _movement = TextEditingController(text: piece?.movement ?? '');
    _note = TextEditingController(text: piece?.note ?? '');
    _bookId = piece?.bookId ?? widget.bookId;
    _programme = piece?.onProgramme ?? true;
    _starred = piece?.starred ?? false;
    _cue = piece?.inCue ?? false;
    _mark = piece?.mark ?? PartMark.sound;
  }

  @override
  void dispose() {
    _title.dispose();
    _composer.dispose();
    _movement.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final bookId = _bookId;
    if (title.isEmpty) {
      setState(() => _error = 'Name the roll.');
      return;
    }
    if (bookId == null) {
      setState(() => _error = 'Add a tin before logging a roll.');
      return;
    }
    final existing = widget.piece;
    final next = ScorePiece(
      id: existing?.id ?? newHallId(),
      bookId: bookId,
      title: title,
      composer: _composer.text.trim(),
      movement: _movement.text.trim(),
      note: _note.text.trim(),
      onProgramme: _programme,
      starred: _starred,
      inCue: _cue,
      cueOrder: existing?.cueOrder ?? -1,
      mark: _mark,
    );
    final notifier = ref.read(hallProvider.notifier);
    if (existing == null) {
      notifier.addPiece(next);
    } else {
      notifier.updatePiece(next);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final books = data?.books ?? const <PracticeBook>[];
    final editing = widget.piece != null;
    return StaffScaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 40),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back, color: type.ink),
              ),
            ),
            Text(editing ? 'The roll' : 'Log a roll', style: type.display(34)),
            const SectionLabel('TITLE'),
            HallField(controller: _title, hint: 'Name the roll'),
            const SectionLabel('STOCK'),
            HallField(controller: _composer, hint: 'Stock or brand'),
            const SectionLabel('ISO'),
            HallField(controller: _movement, hint: 'Speed, format, or count'),
            const SectionLabel('WHICH TIN'),
            if (books.isEmpty)
              ScriptLink(
                '+ new tin',
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BookEditor()),
                  );
                  final staged = ref.read(hallProvider)?.books ?? const <PracticeBook>[];
                  if (staged.isNotEmpty && _bookId == null) {
                    setState(() => _bookId = staged.last.id);
                  }
                },
              )
            else
              for (final book in books)
                ChoiceRow(
                  label: book.title,
                  selected: _bookId == book.id,
                  trailing: book.kind.label,
                  onTap: () => setState(() => _bookId = book.id),
                ),
            const SectionLabel('THIS WEEK'),
            ChoiceRow(
              label: 'On this week’s bath',
              selected: _programme,
              onTap: () => setState(() => _programme = !_programme),
            ),
            ChoiceRow(
              label: 'Star',
              selected: _starred,
              onTap: () => setState(() => _starred = !_starred),
            ),
            ChoiceRow(
              label: 'In the bath',
              selected: _cue,
              onTap: () => setState(() => _cue = !_cue),
            ),
            const SectionLabel('STATE'),
            for (final mark in PartMark.values)
              ChoiceRow(
                label: mark.label,
                selected: _mark == mark,
                onTap: () => setState(() => _mark = mark),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 8),
              child: Text(
                'Mark a roll Developed when the tank is done — sleeve it before Saturday.',
                style: type.italic(18),
              ),
            ),
            const SectionLabel('A NOTE'),
            HallField(
              controller: _note,
              hint: 'Where it sits on the line',
              minLines: 2,
              maxLines: 4,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: type.body(14, color: type.wine)),
            ],
            CenterAction(editing ? 'save the roll >' : 'save this roll >', onTap: _save),
            if (editing)
              Center(
                child: TextButton(
                  onPressed: () async {
                    final ok = await confirmHall(
                      context,
                      title: 'Remove this roll',
                      message: 'This roll leaves the tin, this week’s bath, and the queue.',
                      confirm: 'Remove',
                    );
                    if (!ok || !context.mounted) return;
                    ref.read(hallProvider.notifier).deletePiece(widget.piece!.id);
                    Navigator.pop(context);
                  },
                  child: Text(
                    'remove this roll',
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
