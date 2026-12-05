// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Result of asking for the microphone permission.
enum MicPermission { granted, denied, permanentlyDenied }

/// On-device speech recognition (speech_to_text) with live partial results.
///
/// The live transcript is exposed as a [ValueNotifier] so only the small
/// transcript widget rebuilds while the learner is talking (Fonetic-style).
class SpeechService {
  SpeechService._();

  static final SpeechService instance = SpeechService._();

  final SpeechToText _speech = SpeechToText();

  /// Words heard so far (updates continuously while listening).
  final ValueNotifier<String> transcript = ValueNotifier<String>('');

  final ValueNotifier<bool> isListening = ValueNotifier<bool>(false);

  /// Microphone loudness normalised to 0..1 (drives the waveform).
  final ValueNotifier<double> soundLevel = ValueNotifier<double>(0);

  bool _available = false;
  bool _delivered = true;
  int _session = 0;
  void Function(String text)? _onFinal;
  List<LocaleName>? _locales;

  String lastError = '';

  /// Asks for RECORD_AUDIO at runtime.
  Future<MicPermission> ensureMicPermission() async {
    PermissionStatus status = await Permission.microphone.status;
    if (status.isGranted) return MicPermission.granted;
    status = await Permission.microphone.request();
    if (status.isGranted) return MicPermission.granted;
    if (status.isPermanentlyDenied) return MicPermission.permanentlyDenied;
    return MicPermission.denied;
  }

  /// Prepares the recogniser. Returns false if the device has none.
  Future<bool> initialize() async {
    if (_available) return true;
    try {
      _available = await _speech.initialize(
        onStatus: _onStatus,
        onError: _onError,
        debugLogging: false,
      );
    } catch (e) {
      lastError = '$e';
      _available = false;
    }
    return _available;
  }

  /// Finds the recogniser locale closest to [wanted] (e.g. "bn_BD").
  Future<String?> resolveLocale(String wanted) async {
    try {
      _locales ??= await _speech.locales();
      final List<LocaleName> all = _locales ?? <LocaleName>[];
      final String w = wanted.replaceAll('-', '_').toLowerCase();
      for (final LocaleName l in all) {
        if (l.localeId.replaceAll('-', '_').toLowerCase() == w) return l.localeId;
      }
      final String lang = w.split('_').first;
      for (final LocaleName l in all) {
        final String id = l.localeId.replaceAll('-', '_').toLowerCase();
        if (id == lang || id.startsWith('${lang}_')) return l.localeId;
      }
    } catch (_) {
      // Fall through: use the wanted locale as-is.
    }
    return null;
  }

  /// Starts listening. [onFinal] is called exactly once with the final text
  /// (possibly empty) when the learner stops talking.
  Future<bool> start({
    required String localeId,
    required void Function(String text) onFinal,
  }) async {
    if (!await initialize()) return false;
    try {
      if (_speech.isListening) await _speech.stop();
    } catch (_) {}

    _session++;
    transcript.value = '';
    soundLevel.value = 0;
    _delivered = false;
    _onFinal = onFinal;

    final String? resolved = await resolveLocale(localeId);
    try {
      await _speech.listen(
        onResult: _onResult,
        localeId: resolved ?? localeId,
        listenFor: const Duration(seconds: 25),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        onSoundLevelChange: _onSoundLevel,
      );
      isListening.value = true;
      return true;
    } catch (e) {
      lastError = '$e';
      _deliver(_session);
      return false;
    }
  }

  /// Stops listening; the final result is still delivered to [onFinal].
  Future<void> stop() async {
    try {
      await _speech.stop();
    } catch (_) {}
    final int s = _session;
    Future<void>.delayed(const Duration(milliseconds: 500), () => _deliver(s));
  }

  /// Stops listening and drops the result.
  Future<void> cancel() async {
    _delivered = true;
    _onFinal = null;
    try {
      await _speech.cancel();
    } catch (_) {}
    isListening.value = false;
    soundLevel.value = 0;
  }

  void _onResult(SpeechRecognitionResult result) {
    transcript.value = result.recognizedWords;
    if (result.finalResult) _deliver(_session);
  }

  void _onSoundLevel(double level) {
    // Android reports roughly -2..10, iOS -50..0 - normalise loosely.
    final double normalised = level < 0 && level > -2.5 ? (level + 2.5) / 12.5 : (level + 2) / 12;
    soundLevel.value = normalised.clamp(0.0, 1.0).toDouble();
  }

  void _onStatus(String status) {
    if (status == 'listening') {
      isListening.value = true;
    } else if (status == 'done' || status == 'notListening') {
      final int s = _session;
      Future<void>.delayed(const Duration(milliseconds: 350), () => _deliver(s));
    }
  }

  void _onError(SpeechRecognitionError error) {
    lastError = error.errorMsg;
    final int s = _session;
    Future<void>.delayed(const Duration(milliseconds: 150), () => _deliver(s));
  }

  void _deliver(int session) {
    if (session != _session || _delivered) return;
    _delivered = true;
    isListening.value = false;
    soundLevel.value = 0;
    final void Function(String text)? callback = _onFinal;
    _onFinal = null;
    callback?.call(transcript.value);
  }
}
