import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-speech wrapper (flutter_tts). Works on-device, no internet.
class TtsService {
  TtsService._();

  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();

  /// True while the engine is talking (drives the "Speaking..." indicator).
  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);

  bool _configured = false;
  String? _lastLocale;
  int _token = 0;

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    try {
      // Makes `await speak()` wait until the sentence has been spoken.
      await _tts.awaitSpeakCompletion(true);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _tts.setStartHandler(() => isSpeaking.value = true);
      _tts.setCompletionHandler(() => isSpeaking.value = false);
      _tts.setCancelHandler(() => isSpeaking.value = false);
      _tts.setErrorHandler((dynamic message) => isSpeaking.value = false);
    } catch (e) {
      debugPrint('TTS configure error: $e');
    }
  }

  /// Speaks [text] with the voice for [locale] (e.g. "de-DE").
  /// [rate] 0.5 is the normal speed, 0.3 is slow.
  Future<void> speak(String text, String locale, {double rate = 0.5}) async {
    final String clean = text.trim();
    if (clean.isEmpty) return;
    await _configure();
    final int myToken = ++_token;
    try {
      await _tts.stop();
      if (_lastLocale != locale) {
        await _tts.setLanguage(locale);
        _lastLocale = locale;
      }
      await _tts.setSpeechRate(rate);
      isSpeaking.value = true;
      await _tts.speak(clean).timeout(
            const Duration(seconds: 25),
            onTimeout: () => null,
          );
    } catch (e) {
      debugPrint('TTS speak error: $e');
    } finally {
      if (myToken == _token) isSpeaking.value = false;
    }
  }

  Future<void> stop() async {
    _token++;
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore: engine may not be initialised yet.
    }
    isSpeaking.value = false;
  }

  /// Whether the device has a voice installed for [locale].
  Future<bool> isAvailable(String locale) async {
    try {
      final dynamic result = await _tts.isLanguageAvailable(locale);
      return result == true || result == 1;
    } catch (_) {
      return false;
    }
  }
}
