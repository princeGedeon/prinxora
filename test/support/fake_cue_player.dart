import 'package:prinxora/services/audio/cue_player.dart';

class FakeCuePlayer implements CuePlayer {
  final List<(String, double)> calls = [];
  bool fail = false;
  @override
  Future<void> play(String asset, double volume) async {
    calls.add((asset, volume));
    if (fail) {
      throw StateError('Audio unavailable');
    }
  }

  @override
  Future<void> dispose() async {}
}
