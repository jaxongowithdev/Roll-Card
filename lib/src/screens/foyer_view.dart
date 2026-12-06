import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/hall_share.dart';
import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';

class FoyerView extends ConsumerWidget {
  const FoyerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hallProvider);
    final type = HallType.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final light = data?.light ?? 'phone';

    return ListView(
      padding: EdgeInsets.fromLTRB(22, top + 18, 22, 36),
      children: [
        Text('Dark', style: type.display(34)),
        const SizedBox(height: 22),
        Text('Roll Card', style: type.italic(34)),
        const SizedBox(height: 10),
        Text(
          'A private darkroom log. Nothing leaves this phone.',
          style: type.body(16),
        ),
        const SectionLabel('LIGHT'),
        ChoiceRow(
          label: 'Day paper',
          selected: light == 'ivory',
          onTap: () => ref.read(hallProvider.notifier).setLight('ivory'),
        ),
        ChoiceRow(
          label: 'Night lamp',
          selected: light == 'concert',
          onTap: () => ref.read(hallProvider.notifier).setLight('concert'),
        ),
        ChoiceRow(
          label: 'Match the phone',
          selected: light == 'phone',
          onTap: () => ref.read(hallProvider.notifier).setLight('phone'),
        ),
        const SectionLabel('TANK'),
        _CatalogRow(
          label: 'Export rolls',
          trailing: 'JSON >',
          onTap: () => _export(context, ref),
        ),
        _CatalogRow(
          label: 'Restore rolls',
          trailing: '< FILE',
          onTap: () => _restore(context, ref),
        ),
        const SectionLabel('ABOUT'),
        Text('Version 1.0.0  ·  Offline darkroom log', style: type.body(16)),
        const SizedBox(height: 6),
        Text('No account. No tracking. Local only.', style: type.body(16)),
      ],
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final json = ref.read(hallProvider.notifier).exportCatalog();
      await shareHallJson(json);
    } catch (_) {
      if (!context.mounted) return;
      _note(context, 'Could not export the darkroom.');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        withData: true,
      );
      final bytes = picked?.files.single.bytes;
      if (bytes == null || !context.mounted) return;
      final ok = await confirmHall(
        context,
        title: 'Restore rolls',
        message: 'This replaces every tin and roll on this phone.',
        confirm: 'Restore',
      );
      if (!ok || !context.mounted) return;
      ref.read(hallProvider.notifier).restoreCatalog(utf8.decode(bytes));
      _note(context, 'The darkroom is restored.');
    } on FormatException {
      if (!context.mounted) return;
      _note(context, 'That file is not a Roll Card log.');
    } catch (_) {
      if (!context.mounted) return;
      _note(context, 'Could not restore the darkroom.');
    }
  }

  void _note(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _CatalogRow extends StatelessWidget {
  const _CatalogRow({
    required this.label,
    required this.trailing,
    required this.onTap,
  });

  final String label;
  final String trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = HallType.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Expanded(child: Text(label, style: type.body(18))),
            Text(
              trailing,
              style: type.body(13, color: type.muted, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
