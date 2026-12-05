import 'dart:ui' show Color, TextDirection;

/// One letter / character of a language's writing system (Level 0 content).
class AlphabetLetter {
  /// The native character, e.g. "অ", "ä", "ㄱ", "あ".
  final String letter;

  /// Romanised sound hint shown under the big letter, e.g. "a", "ah", "g/k".
  final String pronunciation;

  /// A native example word that contains / starts with this letter.
  final String exampleWord;

  /// English meaning of [exampleWord].
  final String exampleMeaning;

  const AlphabetLetter({
    required this.letter,
    required this.pronunciation,
    required this.exampleWord,
    required this.exampleMeaning,
  });
}

/// One of the 12 languages that can be learned in Learnify.
class Language {
  /// Short stable id used as a key everywhere (storage, vocab maps):
  /// bn, en, de, fr, pt, es, ko, hi, ur, ar, zh, ja.
  final String id;

  /// English name, e.g. "German".
  final String name;

  /// Name written in the language itself, e.g. "Deutsch".
  final String nativeName;

  /// BCP-47 style code, e.g. "de-DE".
  final String code;

  /// Flag emoji, e.g. "🇩🇪".
  final String flag;

  /// Writing system, e.g. "Latin Script", "Hangul", "Devanagari".
  final String scriptName;

  /// Locale passed to flutter_tts.setLanguage(), e.g. "de-DE".
  final String ttsLocale;

  /// Locale id passed to speech_to_text.listen(localeId: ...). Android and
  /// iOS use an underscore, e.g. "de_DE".
  final String sttLocale;

  /// True for right-to-left scripts (Arabic, Urdu).
  final bool isRtl;

  /// Accent colour for the language card on the home screen.
  final Color color;

  /// The complete alphabet / character list for Level 0.
  final List<AlphabetLetter> alphabet;

  const Language({
    required this.id,
    required this.name,
    required this.nativeName,
    required this.code,
    required this.flag,
    required this.scriptName,
    required this.ttsLocale,
    required this.sttLocale,
    required this.color,
    required this.alphabet,
    this.isRtl = false,
  });

  /// Text direction to use when rendering words of this language.
  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;

  /// Number of letters in [alphabet].
  int get letterCount => alphabet.length;

  /// Used by the home-screen search bar. Matches English name, native name,
  /// script name or code, case-insensitively.
  bool matchesQuery(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        nativeName.toLowerCase().contains(q) ||
        scriptName.toLowerCase().contains(q) ||
        code.toLowerCase().contains(q);
  }

  @override
  bool operator ==(Object other) => other is Language && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
