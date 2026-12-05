import 'dart:ui' show Color;

// ---------------------------------------------------------------------------
// Curriculum skeleton (LibreLingo-style: Course -> Unit -> Skill -> Lesson)
//
//   10 Units  x  2 Skills  x  10 Lessons  x  10 Questions
//   = 20 skills, 200 lessons, 2000 questions per language.
//
// Units follow a CEFR progression: A1 (units 1-4), A2 (units 5-7),
// B1 (units 8-10).
// ---------------------------------------------------------------------------

/// A group of two skills (one banner on the learning path).
class Unit {
  /// 1..10
  final int number;
  final String title;

  /// CEFR level of this unit: "A1", "A2" or "B1".
  final String cefrLevel;

  /// Banner colour and its darker "depth" colour.
  final Color color;
  final Color shadowColor;

  final List<Skill> skills;

  const Unit({
    required this.number,
    required this.title,
    required this.cefrLevel,
    required this.color,
    required this.shadowColor,
    required this.skills,
  });
}

/// One circle node on the Duolingo path. Contains [lessonsPerSkill] lessons.
class Skill {
  static const int lessonsPerSkill = 10;
  static const int questionsPerLesson = 10;

  /// Global skill number 1..20.
  final int number;

  /// Unit this skill belongs to, 1..10.
  final int unitNumber;
  final String title;

  /// Emoji drawn inside the circle node.
  final String icon;

  const Skill({
    required this.number,
    required this.unitNumber,
    required this.title,
    required this.icon,
  });

  String get id => 'skill_$number';

  /// Skills 1, 3, 5 ... are the first skill of their unit.
  bool get isFirstOfUnit => number.isOdd;
}

// ---------------------------------------------------------------------------
// Questions
// ---------------------------------------------------------------------------

/// The four exercise formats mixed into every lesson.
enum QuestionType { multipleChoice, listenAndChoose, fillInBlank, matchPairs }

extension QuestionTypeLabel on QuestionType {
  String get label => switch (this) {
        QuestionType.multipleChoice => 'Multiple choice',
        QuestionType.listenAndChoose => 'Listen & choose',
        QuestionType.fillInBlank => 'Fill in the blank',
        QuestionType.matchPairs => 'Match pairs',
      };
}

/// One pair in a "Match Pairs" exercise.
class MatchPair {
  /// Word in the language being learned.
  final String left;

  /// Its translation in the learner's language (English).
  final String right;

  const MatchPair(this.left, this.right);
}

/// A single exercise. Use the named factories so every type gets exactly
/// the fields it needs.
class Question {
  /// Marker replaced into sentences for fill-in-the-blank questions.
  static const String blank = '___';

  final String id;
  final QuestionType type;

  /// Instruction shown to the learner, e.g. 'What is "Hello" in German?'.
  final String prompt;

  /// Optional big text under the prompt (e.g. the sentence containing "___").
  final String? displayText;

  /// Text read aloud by flutter_tts (Listen & Choose, or after answering).
  final String? speakText;

  /// Answer options (multiple choice, listen & choose, fill in the blank).
  final List<String> options;

  /// The right option. Empty for [QuestionType.matchPairs].
  final String correctAnswer;

  /// Pairs for [QuestionType.matchPairs].
  final List<MatchPair> pairs;

  /// Optional hint, e.g. the English translation of a fill-in sentence.
  final String? hint;

  const Question({
    required this.id,
    required this.type,
    required this.prompt,
    required this.correctAnswer,
    this.displayText,
    this.speakText,
    this.options = const <String>[],
    this.pairs = const <MatchPair>[],
    this.hint,
  });

  /// "What is Hello in German?"  ->  pick the right word from [options].
  factory Question.multipleChoice({
    required String id,
    required String prompt,
    required List<String> options,
    required String correctAnswer,
    String? displayText,
    String? speakText,
    String? hint,
  }) {
    return Question(
      id: id,
      type: QuestionType.multipleChoice,
      prompt: prompt,
      displayText: displayText,
      speakText: speakText,
      options: options,
      correctAnswer: correctAnswer,
      hint: hint,
    );
  }

  /// Audio is played (speakText); the learner picks the word they heard.
  factory Question.listenAndChoose({
    required String id,
    required String prompt,
    required String speakText,
    required List<String> options,
    required String correctAnswer,
  }) {
    return Question(
      id: id,
      type: QuestionType.listenAndChoose,
      prompt: prompt,
      speakText: speakText,
      options: options,
      correctAnswer: correctAnswer,
    );
  }

  /// [displayText] contains [blank]; the learner picks the missing word.
  /// [speakText] is the full sentence read aloud after answering.
  factory Question.fillInBlank({
    required String id,
    required String prompt,
    required String displayText,
    required String speakText,
    required List<String> options,
    required String correctAnswer,
    String? hint,
  }) {
    return Question(
      id: id,
      type: QuestionType.fillInBlank,
      prompt: prompt,
      displayText: displayText,
      speakText: speakText,
      options: options,
      correctAnswer: correctAnswer,
      hint: hint,
    );
  }

  /// Match every word on the left with its translation on the right.
  factory Question.matchPairs({
    required String id,
    required String prompt,
    required List<MatchPair> pairs,
  }) {
    return Question(
      id: id,
      type: QuestionType.matchPairs,
      prompt: prompt,
      correctAnswer: '',
      pairs: pairs,
    );
  }

  /// Checks a tapped option. Match-pairs questions are validated pair by
  /// pair on the lesson screen instead.
  bool isCorrect(String answer) => answer.trim() == correctAnswer.trim();
}

// ---------------------------------------------------------------------------
// Lessons
// ---------------------------------------------------------------------------

/// One lesson: [Skill.questionsPerLesson] mixed questions.
class Lesson {
  final String languageId;

  /// Global skill number 1..20.
  final int skillNumber;

  /// Lesson number inside the skill, 1..10.
  final int number;

  final List<Question> questions;

  const Lesson({
    required this.languageId,
    required this.skillNumber,
    required this.number,
    required this.questions,
  });

  /// Stable key used to store completion, e.g. "de:3:7".
  String get id => makeId(languageId, skillNumber, number);

  String get title => 'Lesson $number';

  static String makeId(String languageId, int skillNumber, int lessonNumber) =>
      '$languageId:$skillNumber:$lessonNumber';
}

/// Outcome of a finished lesson, shown on the celebration screen.
class LessonResult {
  final int correct;
  final int total;
  final int xpEarned;
  final int heartsLost;

  const LessonResult({
    required this.correct,
    required this.total,
    required this.xpEarned,
    required this.heartsLost,
  });

  /// Accuracy in percent (0..100).
  double get accuracy => total == 0 ? 0 : correct / total * 100;
}

// ---------------------------------------------------------------------------
// Source data used by the question generator in curriculum_data.dart
// (real native words for every language - PanLex-style bilingual lexicon)
// ---------------------------------------------------------------------------

/// Order of the 12 languages inside every pipe-separated content line.
const List<String> kLanguageOrder = <String>[
  'bn', 'en', 'de', 'fr', 'pt', 'es', 'ko', 'hi', 'ur', 'ar', 'zh', 'ja',
];

/// One word or short phrase translated into all 12 languages.
class VocabItem {
  /// languageId -> native text, e.g. {'en': 'Hello', 'de': 'Hallo', ...}.
  final Map<String, String> words;

  const VocabItem(this.words);

  /// Parses one content line: "bn|en|de|fr|pt|es|ko|hi|ur|ar|zh|ja".
  factory VocabItem.parse(String line) {
    final List<String> parts = line.split('|');
    final Map<String, String> map = <String, String>{};
    for (int i = 0; i < kLanguageOrder.length; i++) {
      map[kLanguageOrder[i]] = i < parts.length ? parts[i].trim() : '';
    }
    return VocabItem(map);
  }

  String textFor(String languageId) => words[languageId] ?? '';
}

/// A short sentence translated into all 12 languages, used for
/// fill-in-the-blank questions.
class PhraseItem {
  /// Full sentence per language.
  final Map<String, String> sentences;

  /// Sentence per language with the hidden word replaced by "___".
  final Map<String, String> masked;

  /// The hidden word per language.
  final Map<String, String> blanks;

  const PhraseItem({
    required this.sentences,
    required this.masked,
    required this.blanks,
  });

  /// Parses one content line in the same 12-language order. The word to hide
  /// is wrapped in square brackets, e.g. "Ich habe [Hunger]".
  factory PhraseItem.parse(String line) {
    final List<String> parts = line.split('|');
    final Map<String, String> sentences = <String, String>{};
    final Map<String, String> masked = <String, String>{};
    final Map<String, String> blanks = <String, String>{};
    for (int i = 0; i < kLanguageOrder.length; i++) {
      final String id = kLanguageOrder[i];
      final String p = i < parts.length ? parts[i].trim() : '';
      final int a = p.indexOf('[');
      final int b = p.indexOf(']');
      if (a >= 0 && b > a) {
        final String blank = p.substring(a + 1, b);
        sentences[id] = p.substring(0, a) + blank + p.substring(b + 1);
        masked[id] = p.substring(0, a) + Question.blank + p.substring(b + 1);
        blanks[id] = blank;
      } else {
        sentences[id] = p;
        masked[id] = p;
        blanks[id] = '';
      }
    }
    return PhraseItem(sentences: sentences, masked: masked, blanks: blanks);
  }

  String sentenceFor(String languageId) => sentences[languageId] ?? '';
  String maskedFor(String languageId) => masked[languageId] ?? '';
  String blankFor(String languageId) => blanks[languageId] ?? '';
}

/// Raw (still unparsed) content lines of one skill.
class SkillSeed {
  final int skill;
  final List<String> vocab;
  final List<String> phrases;

  const SkillSeed(this.skill, this.vocab, this.phrases);
}

/// All parsed content of one skill: the skill itself plus its word and
/// sentence banks.
class SkillContent {
  final Skill skill;
  final List<VocabItem> vocab;
  final List<PhraseItem> phrases;

  const SkillContent({
    required this.skill,
    required this.vocab,
    required this.phrases,
  });
}
