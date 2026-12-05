import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Tiny feedback sounds (correct / wrong / lesson done) generated in code,
/// so the app needs no audio asset files. Played with audioplayers.
class SoundService {
  SoundService._();

  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer();

  late final Uint8List _correct = _tone(<double>[660, 880], 0.09);
  late final Uint8List _wrong = _tone(<double>[220, 165], 0.14);
  late final Uint8List _done = _tone(<double>[523, 659, 784, 1047], 0.11);

  bool enabled = true;

  Future<void> playCorrect() => _play(_correct);
  Future<void> playWrong() => _play(_wrong);
  Future<void> playDone() => _play(_done);

  Future<void> _play(Uint8List bytes) async {
    if (!enabled) return;
    try {
      await _player.stop();
      await _player.play(BytesSource(bytes), volume: 0.6);
    } catch (e) {
      // Sound is a nice-to-have: never crash a lesson because of it.
      debugPrint('Sound error: $e');
    }
  }

  /// Builds a 16-bit mono WAV containing one short sine note per frequency.
  static Uint8List _tone(List<double> frequencies, double noteSeconds) {
    const int rate = 22050;
    final int perNote = (rate * noteSeconds).round();
    final int total = perNote * frequencies.length;
    final ByteData data = ByteData(44 + total * 2);

    void writeText(int offset, String text) {
      for (int i = 0; i < text.length; i++) {
        data.setUint8(offset + i, text.codeUnitAt(i));
      }
    }

    writeText(0, 'RIFF');
    data.setUint32(4, 36 + total * 2, Endian.little);
    writeText(8, 'WAVE');
    writeText(12, 'fmt ');
    data.setUint32(16, 16, Endian.little);
    data.setUint16(20, 1, Endian.little);
    data.setUint16(22, 1, Endian.little);
    data.setUint32(24, rate, Endian.little);
    data.setUint32(28, rate * 2, Endian.little);
    data.setUint16(32, 2, Endian.little);
    data.setUint16(34, 16, Endian.little);
    writeText(36, 'data');
    data.setUint32(40, total * 2, Endian.little);

    int pos = 44;
    for (final double f in frequencies) {
      for (int i = 0; i < perNote; i++) {
        final double t = i / rate;
        final double envelope = math.min(1.0, math.min(i / 200, (perNote - i) / 400));
        final double v = math.sin(2 * math.pi * f * t) * envelope * 0.5;
        data.setInt16(pos, (v * 32767).round(), Endian.little);
        pos += 2;
      }
    }
    return data.buffer.asUint8List();
  }
}
