import 'dart:math' as math;

// ---------------------------------------------------------------------------
// Live Talking models (Fonetic-style pronunciation practice + Nouv-style
// tutor conversation flow). Everything runs on-device.
// ---------------------------------------------------------------------------

/// Difficulty chosen on the setup screen.
enum Difficulty { beginner, intermediate, advanced }

extension DifficultyInfo on Difficulty {
  String get label => switch (this) {
        Difficulty.beginner => 'Beginner',
        Difficulty.intermediate => 'Intermediate',
        Difficulty.advanced => 'Advanced',
      };

  /// CEFR level this difficulty roughly corresponds to.
  String get cefr => switch (this) {
        Difficulty.beginner => 'A1',
        Difficulty.intermediate => 'A2',
        Difficulty.advanced => 'B1',
      };

  String get description => switch (this) {
        Difficulty.beginner => 'See the sentence and its translation',
        Difficulty.intermediate => 'See only the translation',
        Difficulty.advanced => 'Listen and answer from memory',
      };

  /// How many sentences a guided session contains.
  int get turnCount => switch (this) {
        Difficulty.beginner => 5,
        Difficulty.intermediate => 7,
        Difficulty.advanced => 10,
      };

  /// Beginner sees the sentence they must say.
  bool get showExpectedText => this == Difficulty.beginner;

  /// Beginner and intermediate see the English translation as a hint.
  bool get showTranslationHint => this != Difficulty.advanced;
}

/// One exchange of a scripted conversation.
class DialogueTurn {
  /// What the AI tutor says (target language) - spoken with flutter_tts.
  final String aiText;
  final String aiTranslation;

  /// What the learner is expected to answer (target language).
  /// The spoken answer is scored against this text.
  final String expected;
  final String expectedTranslation;

  const DialogueTurn({
    required this.aiText,
    required this.aiTranslation,
    required this.expected,
    required this.expectedTranslation,
  });
}

/// A free-talk question the tutor asks in the target language.
class FreeTalkPrompt {
  final String text;
  final String translation;

  const FreeTalkPrompt({required this.text, required this.translation});
}

/// One of the 8 conversation scenarios (Airport, Restaurant, ...).
class TalkingScenario {
  final String id;
  final String title;
  final String emoji;
  final String description;

  /// languageId -> turns, authored from easy to hard.
  final Map<String, List<DialogueTurn>> turnsByLanguage;

  const TalkingScenario({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
    required this.turnsByLanguage,
  });

  /// Returns the window of turns used for [difficulty]. Turns are authored
  /// from easy to hard: beginner starts at the first one, advanced plays
  /// through all of them, intermediate sits in between.
  List<DialogueTurn> turnsFor(String languageId, Difficulty difficulty) {
    final List<DialogueTurn> all = turnsByLanguage[languageId] ?? const <DialogueTurn>[];
    if (all.isEmpty) return const <DialogueTurn>[];

    final int count = math.min(difficulty.turnCount, all.length);
    final int start = switch (difficulty) {
      Difficulty.beginner => 0,
      Difficulty.intermediate => (all.length - count) ~/ 2,
      Difficulty.advanced => 0,
    };
    return all.sublist(start, start + count);
  }
}

// ---------------------------------------------------------------------------
// Scoring results
// ---------------------------------------------------------------------------

/// One word of the expected sentence and whether the learner said it.
class WordResult {
  final String word;
  final bool isCorrect;

  const WordResult({required this.word, required this.isCorrect});
}

/// Feedback band for a score.
enum FeedbackLevel { excellent, good, retry }

/// Result of comparing what the learner said with the expected sentence.
class PronunciationResult {
  /// A sentence counts as passed when the score is above this value.
  static const int passThreshold = 70;

  /// 0..100
  final int score;

  /// Expected words, each flagged green (correct) or red (wrong / missing).
  final List<WordResult> words;

  /// What speech_to_text heard.
  final String recognized;

  /// The sentence the learner should have said.
  final String expected;

  const PronunciationResult({
    required this.score,
    required this.words,
    required this.recognized,
    required this.expected,
  });

  bool get passed => score > passThreshold;

  int get correctWordCount => words.where((WordResult w) => w.isCorrect).length;

  /// > 80 excellent, 60..80 good, < 60 retry.
  FeedbackLevel get level {
    if (score > 80) return FeedbackLevel.excellent;
    if (score >= 60) return FeedbackLevel.good;
    return FeedbackLevel.retry;
  }

  /// Message shown right after the attempt. A score of 71-80 is in the
  /// "good" band but still passes, so it says "Good job!" and moves on;
  /// 60-70 says "Good, try again".
  String get feedback => switch (level) {
        FeedbackLevel.excellent => 'Excellent!',
        FeedbackLevel.good => passed ? 'Good job!' : 'Good, try again',
        FeedbackLevel.retry => 'Try to say: $expected',
      };
}

// ---------------------------------------------------------------------------
// Chat + session
// ---------------------------------------------------------------------------

/// One WhatsApp-style chat bubble.
class TalkingMessage {
  final String id;

  /// True for the AI tutor, false for the learner.
  final bool isAi;
  final String text;
  final String? translation;

  /// Only set for learner bubbles that were scored.
  final PronunciationResult? result;
  final DateTime time;

  const TalkingMessage({
    required this.id,
    required this.isAi,
    required this.text,
    required this.time,
    this.translation,
    this.result,
  });
}

/// Shown on the end screen of a talking session.
class TalkingSummary {
  final String languageId;
  final String scenarioTitle;
  final int totalSentences;

  /// Mean score (0..100) over all completed sentences.
  final int averageScore;

  /// Share (0..100) of expected words that were pronounced correctly.
  final int pronunciationScore;
  final int xpEarned;
  final int newWordsLearned;

  const TalkingSummary({
    required this.languageId,
    required this.scenarioTitle,
    required this.totalSentences,
    required this.averageScore,
    required this.pronunciationScore,
    required this.xpEarned,
    required this.newWordsLearned,
  });
}

/// Mutable state of one running conversation. A session without a
/// [scenario] is a Free Talk session.
class TalkingSession {
  /// XP awarded for every sentence that passes.
  static const int xpPerSentence = 20;

  final String languageId;
  final TalkingScenario? scenario;
  final Difficulty difficulty;

  /// Scripted turns (empty in free talk).
  final List<DialogueTurn> turns;

  int turnIndex = 0;
  int xpEarned = 0;

  final List<int> _scores = <int>[];
  int _wordsCorrect = 0;
  int _wordsTotal = 0;
  final Set<String> _newWords = <String>{};

  TalkingSession({
    required this.languageId,
    required this.difficulty,
    this.scenario,
    this.turns = const <DialogueTurn>[],
  });

  bool get isFreeTalk => scenario == null;

  DialogueTurn? get currentTurn =>
      (!isFreeTalk && turnIndex < turns.length) ? turns[turnIndex] : null;

  /// True when every scripted turn has been completed.
  bool get isFinished => !isFreeTalk && turnIndex >= turns.length;

  /// 0..1 progress through the scripted turns.
  double get progress => (isFreeTalk || turns.isEmpty) ? 0 : turnIndex / turns.length;

  int get sentencesCompleted => _scores.length;

  /// Records a finished sentence and moves to the next scripted turn.
  /// Call it when the learner passes, or when they choose to skip on.
  /// Returns the XP gained (0 if the sentence did not pass).
  int completeSentence(
    PronunciationResult result, {
    List<String> learnedWords = const <String>[],
  }) {
    _scores.add(result.score);
    _wordsCorrect += result.correctWordCount;
    _wordsTotal += result.words.length;

    int gained = 0;
    if (result.passed) {
      gained = xpPerSentence;
      xpEarned += gained;
      for (final String w in learnedWords) {
        final String clean = w.trim().toLowerCase();
        if (clean.isNotEmpty) _newWords.add(clean);
      }
    }
    if (!isFreeTalk) turnIndex++;
    return gained;
  }

  TalkingSummary buildSummary() {
    final int total = _scores.length;
    final int sum = _scores.fold<int>(0, (int a, int b) => a + b);
    final int average = total == 0 ? 0 : (sum / total).round();
    final int pronunciation =
        _wordsTotal == 0 ? 0 : (_wordsCorrect / _wordsTotal * 100).round();

    return TalkingSummary(
      languageId: languageId,
      scenarioTitle: scenario?.title ?? 'Free Talk',
      totalSentences: total,
      averageScore: average,
      pronunciationScore: pronunciation,
      xpEarned: xpEarned,
      newWordsLearned: _newWords.length,
    );
  }
}
