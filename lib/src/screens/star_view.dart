import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hall_data.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';
import 'piece_page.dart';

class StarView extends ConsumerWidget {
  const StarView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final starred = data?.starred ?? const <ScorePiece>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(22, top + 18, 22, 0),
          child: Text('Service', style: type.display(34)),
        ),
        Expanded(
          child: starred.isEmpty
              ? const EmptyStand(
                  title: 'Nothing starred',
                  message: 'Star a part you want to service next.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                  children: [
                    Text('service next', style: type.italic(26)),
                    const SizedBox(height: 8),
                    for (final piece in starred)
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
                ),
        ),
      ],
    );
  }
}
