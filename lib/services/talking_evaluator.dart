import 'dart:math' as math;

import '../models/talking_model.dart';

/// One word (or one character for Chinese / Japanese) of a sentence.
class _Token {
  /// Text as written, shown to the learner.
  final String display;

  /// Lower-cased, punctuation-free form used for comparing.
  final String norm;

  const _Token(this.display, this.norm);
}

/// Scores how well the recognised speech matches the expected sentence.
///
/// Fonetic-style pipeline:
///   1. lowercase + remove punctuation (+ fold accents / Arabic marks),
///   2. split into words (characters for Chinese and Japanese),
///   3. align both word lists with a Levenshtein edit distance,
///   4. Word Error Rate (WER) + character similarity -> score 0..100.
class TalkingEvaluator {
  TalkingEvaluator._();

  static const Map<String, String> _fold = <String, String>{
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a',
    'ç': 'c',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ñ': 'n',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
    'ý': 'y', 'ÿ': 'y',
    'ß': 'ss', 'œ': 'oe', 'æ': 'ae',
    // Arabic / Urdu letter variants
    'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ى': 'ي', 'ة': 'ه',
    'ک': 'ك', 'ی': 'ي', 'ہ': 'ه', 'ۂ': 'ه',
  };

  static bool _isCharBased(String languageId) => languageId == 'zh' || languageId == 'ja';

  /// Arabic short vowels / tatweel are ignored when comparing.
  static bool _isArabicMark(int rune) =>
      (rune >= 0x064B && rune <= 0x065F) || rune == 0x0670 || rune == 0x0640;

  /// Lower-cases, folds accents and removes punctuation.
  static String normalize(String input) {
    final StringBuffer buffer = StringBuffer();
    for (final int rune in input.toLowerCase().runes) {
      if (_isArabicMark(rune)) continue;
      final String ch = String.fromCharCode(rune);
      buffer.write(_fold[ch] ?? ch);
    }
    final String cleaned = buffer
        .toString()
        .replaceAll(RegExp(r'[^\p{L}\p{N}\p{M}\s]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned;
  }

  static List<_Token> _tokens(String text, String languageId) {
    final List<_Token> out = <_Token>[];
    if (_isCharBased(languageId)) {
      for (final int rune in text.runes) {
        final String ch = String.fromCharCode(rune);
        if (ch.trim().isEmpty) continue;
        final String n = normalize(ch).replaceAll(' ', '');
        if (n.isEmpty) continue;
        out.add(_Token(ch, n));
      }
    } else {
      for (final String w in text.trim().split(RegExp(r'\s+'))) {
        final String n = normalize(w).replaceAll(' ', '');
        if (n.isEmpty) continue;
        out.add(_Token(w, n));
      }
    }
    return out;
  }

  /// Levenshtein edit distance between two strings (by Unicode characters).
  static int levenshtein(String a, String b) {
    final List<int> s = a.runes.toList();
    final List<int> t = b.runes.toList();
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;
    List<int> prev = List<int>.generate(t.length + 1, (int i) => i);
    List<int> curr = List<int>.filled(t.length + 1, 0);
    for (int i = 1; i <= s.length; i++) {
      curr[0] = i;
      for (int j = 1; j <= t.length; j++) {
        final int cost = s[i - 1] == t[j - 1] ? 0 : 1;
        curr[j] = math.min(math.min(curr[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
      }
      final List<int> swap = prev;
      prev = curr;
      curr = swap;
    }
    return prev[t.length];
  }

  /// Two words count as equal when identical or (for longer words) when
  /// they are at least 75 % similar - this forgives tiny recogniser slips.
  static bool _wordsMatch(String a, String b) {
    if (a == b) return true;
    final int longest = math.max(a.runes.length, b.runes.length);
    if (math.min(a.runes.length, b.runes.length) < 4) return false;
    return 1 - levenshtein(a, b) / longest >= 0.75;
  }

  /// Scores [recognized] against the sentence the learner should say.
  static PronunciationResult evaluate({
    required String expected,
    required String recognized,
    required String languageId,
  }) {
    final List<_Token> exp = _tokens(expected, languageId);
    final List<_Token> rec = _tokens(recognized, languageId);

    if (exp.isEmpty) {
      return PronunciationResult(
        score: 0,
        words: const <WordResult>[],
        recognized: recognized,
        expected: expected,
      );
    }
    if (rec.isEmpty) {
      return PronunciationResult(
        score: 0,
        words: exp.map((_Token t) => WordResult(word: t.display, isCorrect: false)).toList(),
        recognized: recognized,
        expected: expected,
      );
    }

    final int n = exp.length;
    final int m = rec.length;

    // Word-level edit distance matrix.
    final List<List<int>> dp = List<List<int>>.generate(
      n + 1,
      (int i) => List<int>.filled(m + 1, 0),
    );
    for (int i = 0; i <= n; i++) {
      dp[i][0] = i;
    }
    for (int j = 0; j <= m; j++) {
      dp[0][j] = j;
    }
    for (int i = 1; i <= n; i++) {
      for (int j = 1; j <= m; j++) {
        final int cost = _wordsMatch(exp[i - 1].norm, rec[j - 1].norm) ? 0 : 1;
        dp[i][j] = math.min(
          math.min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
          dp[i - 1][j - 1] + cost,
        );
      }
    }

    // Trace back to learn which expected words were said.
    final List<bool> matched = List<bool>.filled(n, false);
    int i = n;
    int j = m;
    while (i > 0 && j > 0) {
      final bool same = _wordsMatch(exp[i - 1].norm, rec[j - 1].norm);
      if (same && dp[i][j] == dp[i - 1][j - 1]) {
        matched[i - 1] = true;
        i--;
        j--;
      } else if (dp[i][j] == dp[i - 1][j - 1] + 1) {
        i--;
        j--;
      } else if (dp[i][j] == dp[i - 1][j] + 1) {
        i--;
      } else {
        j--;
      }
    }

    final double wer = (dp[n][m] / n).clamp(0.0, 1.0).toDouble();
    final String expJoined = exp.map((_Token t) => t.norm).join(' ');
    final String recJoined = rec.map((_Token t) => t.norm).join(' ');
    final int longest = math.max(expJoined.runes.length, recJoined.runes.length);
    final double charSimilarity =
        longest == 0 ? 0 : 1 - levenshtein(expJoined, recJoined) / longest;

    final double blended = 0.7 * (1 - wer) + 0.3 * charSimilarity.clamp(0.0, 1.0).toDouble();
    final int score = (blended * 100).round().clamp(0, 100).toInt();

    return PronunciationResult(
      score: score,
      words: List<WordResult>.generate(
        n,
        (int k) => WordResult(word: exp[k].display, isCorrect: matched[k]),
      ),
      recognized: recognized,
      expected: expected,
    );
  }

  /// Free Talk has no expected sentence, so the learner is rewarded for
  /// answering with real sentences: 2+ words pass, 3+ words are excellent.
  static PronunciationResult evaluateFree({
    required String recognized,
    required String languageId,
  }) {
    final List<_Token> tokens = _tokens(recognized, languageId);
    final int words = _isCharBased(languageId) ? (tokens.length / 2).ceil() : tokens.length;
    final int score = words == 0 ? 0 : math.min(100, 50 + words * 12);
    return PronunciationResult(
      score: score,
      words: tokens.map((_Token t) => WordResult(word: t.display, isCorrect: true)).toList(),
      recognized: recognized,
      expected: recognized,
    );
  }

  /// Distinct words of [sentence] (3+ letters) - used for "new words learned".
  static List<String> keyWords(String sentence, String languageId) {
    final Set<String> out = <String>{};
    for (final _Token t in _tokens(sentence, languageId)) {
      if (_isCharBased(languageId) || t.norm.runes.length >= 3) out.add(t.norm);
    }
    return out.toList();
  }
}
