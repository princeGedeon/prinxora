import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Original synthesized cues: no downloaded recording, instrument or font.
void main() {
  final directory = Directory('assets/sounds')..createSync(recursive: true);
  const rate = 22050;
  const duration = 1.65;
  const notes = <String, List<double>>{
    'work': [523.25, 659.25, 783.99],
    'short': [659.25, 880],
    'long': [440, 659.25, 880],
  };
  for (final style in ['chime', 'wood', 'crystal']) {
    for (final cue in notes.entries) {
      final samples = (rate * duration).round();
      final bytes = ByteData(44 + samples * 2);
      void text(int at, String value) {
        for (var i = 0; i < value.length; i++) {
          bytes.setUint8(at + i, value.codeUnitAt(i));
        }
      }

      text(0, 'RIFF');
      bytes.setUint32(4, bytes.lengthInBytes - 8, Endian.little);
      text(8, 'WAVE');
      text(12, 'fmt ');
      bytes.setUint32(16, 16, Endian.little);
      bytes.setUint16(20, 1, Endian.little);
      bytes.setUint16(22, 1, Endian.little);
      bytes.setUint32(24, rate, Endian.little);
      bytes.setUint32(28, rate * 2, Endian.little);
      bytes.setUint16(32, 2, Endian.little);
      bytes.setUint16(34, 16, Endian.little);
      text(36, 'data');
      bytes.setUint32(40, samples * 2, Endian.little);
      for (var sample = 0; sample < samples; sample++) {
        final time = sample / rate;
        var value = 0.0;
        for (var n = 0; n < cue.value.length; n++) {
          final t = time - n * .18;
          if (t < 0) {
            continue;
          }
          final f = cue.value[n];
          final envelope =
              (1 - math.exp(-t * 95)) *
              math.exp(-t * (style == 'wood' ? 12 : 5));
          final sine = math.sin(2 * math.pi * f * t);
          final wave = switch (style) {
            'wood' => .8 * sine + .2 * math.sin(2 * math.pi * f * 3 * t),
            'crystal' =>
              .75 * sine + .18 * math.sin(2 * math.pi * f * 2.77 * t),
            _ => .85 * sine + .15 * math.sin(2 * math.pi * f * 2 * t),
          };
          value += wave * envelope * .28;
        }
        final fade = ((duration - time) / .04).clamp(0.0, 1.0);
        bytes.setInt16(
          44 + sample * 2,
          (value * fade * 32767).round().clamp(-32767, 32767),
          Endian.little,
        );
      }
      File('${directory.path}/${style}_${cue.key}.wav')
          .writeAsBytesSync(bytes.buffer.asUint8List());
    }
  }
  stdout.writeln('9 original PCM WAV cues generated.');
}
