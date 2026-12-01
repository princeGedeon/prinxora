import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('native audio plays a bundled cue through to completion', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    final player = AudioPlayer();
    try {
      await tester.runAsync(() async {
        final completed = player.onPlayerComplete.first.timeout(
          const Duration(seconds: 20),
        );
        await player.play(AssetSource('sounds/chime_work.wav'), volume: .15);
        await completed;
      });
    } finally {
      await player.dispose();
    }
  });
}
