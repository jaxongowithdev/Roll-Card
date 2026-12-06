import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'piece_page.dart';

class CueView extends ConsumerWidget {
  const CueView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final cue = data?.cuePieces ?? const <ScorePiece>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(22, top + 18, 22, 0),
          child: Text('Bath', style: type.display(34)),
        ),
        Expanded(
          child: cue.isEmpty
              ? const EmptyStand(
                  title: 'The bath is clear',
                  message: 'Put a roll in the bath so it is ready for the tank.',
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(22, 12, 8, 24),
                  itemCount: cue.length,
                  onReorderItem: (oldIndex, newIndex) {
                    ref.read(hallProvider.notifier).reorderCue(oldIndex, newIndex);
                  },
                  proxyDecorator: (child, index, animation) {
                    return Material(color: type.paper, child: child);
                  },
                  header: Padding(
                    padding: const EdgeInsets.only(bottom: 8, right: 14),
                    child: Text('before the bath', style: type.italic(26)),
                  ),
                  itemBuilder: (context, index) {
                    final piece = cue[index];
                    return PieceTile(
                      key: ValueKey(piece.id),
                      piece: piece,
                      leading: roman(index + 1),
                      caption: pieceCaption(piece, data?.bookById(piece.bookId)),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => PieceEditor(piece: piece)),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
