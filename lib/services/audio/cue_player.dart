import 'package:audioplayers/audioplayers.dart';

abstract interface class CuePlayer {
  Future<void> play(String asset, double volume);
  Future<void> dispose();
}

class AssetCuePlayer implements CuePlayer {
  AudioPlayer? _player;
  bool _disposed = false;
  @override
  Future<void> play(String asset, double volume) async {
    if (_disposed) {
      return;
    }
    final player = _player ??= AudioPlayer();
    await player.stop();
    if (_disposed) {
      return;
    }
    await player.play(
      AssetSource(asset),
      volume: volume,
      mode: PlayerMode.mediaPlayer,
    );
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _player?.dispose();
  }
}
