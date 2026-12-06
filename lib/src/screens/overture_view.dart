import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/hall_controller.dart';
import '../widgets/hall_theme.dart';

class OvertureView extends ConsumerWidget {
  const OvertureView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = HallType.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: HallPalette.stage,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => ref.read(hallProvider.notifier).finishOverture(),
                    child: Text(
                      'SKIP',
                      style: type.body(13, color: HallPalette.mist, weight: FontWeight.w700),
                    ),
                  ),
                ),
                const Spacer(flex: 4),
                const Center(child: HallClef(height: 96)),
                const SizedBox(height: 24),
                Text(
                  'Spoke Card',
                  textAlign: TextAlign.center,
                  style: type.display(48, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  'A shop log for the bike. One rack per part. Know which chain is still worn before Saturday.',
                  textAlign: TextAlign.center,
                  style: type.body(17, color: HallPalette.blush),
                ),
                const Spacer(flex: 5),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: HallPalette.gold,
                      foregroundColor: HallPalette.ink,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: const RoundedRectangleBorder(),
                    ),
                    onPressed: () => ref.read(hallProvider.notifier).finishOverture(),
                    child: const Text(
                      'Open the shop',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
