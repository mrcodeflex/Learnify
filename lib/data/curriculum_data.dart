import 'dart:math' as math;
import 'dart:ui' show Color;

import '../models/lesson_model.dart';
import 'content/skills_01_05.dart';
import 'content/skills_06_10.dart';
import 'content/skills_11_15.dart';
import 'content/skills_16_20.dart';
import 'languages_data.dart';

/// The complete course: 10 units x 2 skills x 10 lessons x 10 questions.
///
/// * The unit / skill skeleton (LibreLingo-style skill tree, CEFR A1 -> B1)
///   is defined in [units].
/// * Real native words and sentences for all 12 languages live in
///   `content/skills_*.dart` (one pipe-separated line per word / phrase).
/// * [lessonsFor] turns those word banks into 10 lessons of 10 mixed
///   questions per skill - 2000 questions per language, 24,000 in total.
///   More words in a skill's bank = more variety, no code change needed.
class CurriculumData {
  CurriculumData._();

  static const int unitCount = 10;
  static const int skillCount = 20;
  static const int lessonsPerLanguage = skillCount * Skill.lessonsPerSkill; // 200
  static const int questionsPerLanguage = lessonsPerLanguage * Skill.questionsPerLesson; // 2000

  // ------------------------------------------------------------- skill tree

  static const List<Unit> units = <Unit>[
    Unit(
      number: 1,
      title: 'Basics & Greetings',
      cefrLevel: 'A1',
      color: Color(0xFF58CC02),
      shadowColor: Color(0xFF58A700),
      skills: <Skill>[
        Skill(number: 1, unitNumber: 1, title: 'Greetings & Hello', icon: '👋'),
        Skill(number: 2, unitNumber: 1, title: 'Goodbye & Politeness', icon: '🙏'),
      ],
    ),
    Unit(
      number: 2,
      title: 'Numbers & Time',
      cefrLevel: 'A1',
      color: Color(0xFF1CB0F6),
      shadowColor: Color(0xFF1899D6),
      skills: <Skill>[
        Skill(number: 3, unitNumber: 2, title: 'Numbers 1-100', icon: '🔢'),
        Skill(number: 4, unitNumber: 2, title: 'Days, Months, Time', icon: '📅'),
      ],
    ),
    Unit(
      number: 3,
      title: 'Family & People',
      cefrLevel: 'A1',
      color: Color(0xFFCE82FF),
      shadowColor: Color(0xFFA568CC),
      skills: <Skill>[
        Skill(number: 5, unitNumber: 3, title: 'Family Members', icon: '👪'),
        Skill(number: 6, unitNumber: 3, title: 'Describing People', icon: '🧑'),
      ],
    ),
    Unit(
      number: 4,
      title: 'Food & Drink',
      cefrLevel: 'A1',
      color: Color(0xFFFF9600),
      shadowColor: Color(0xFFD97E00),
      skills: <Skill>[
        Skill(number: 7, unitNumber: 4, title: 'Food & Vegetables', icon: '🍎'),
        Skill(number: 8, unitNumber: 4, title: 'At Restaurant & Drink', icon: '🍽'),
      ],
    ),
    Unit(
      number: 5,
      title: 'Daily Life & Home',
      cefrLevel: 'A2',
      color: Color(0xFF00CD9C),
      shadowColor: Color(0xFF00A87E),
      skills: <Skill>[
        Skill(number: 9, unitNumber: 5, title: 'Home & Rooms', icon: '🏠'),
        Skill(number: 10, unitNumber: 5, title: 'Daily Routine', icon: '⏰'),
      ],
    ),
    Unit(
      number: 6,
      title: 'Travel & Transport',
      cefrLevel: 'A2',
      color: Color(0xFFFF4B4B),
      shadowColor: Color(0xFFD33131),
      skills: <Skill>[
        Skill(number: 11, unitNumber: 6, title: 'Travel & Directions', icon: '🧭'),
        Skill(number: 12, unitNumber: 6, title: 'Transport & Airport', icon: '✈'),
      ],
    ),
    Unit(
      number: 7,
      title: 'Shopping & Money',
      cefrLevel: 'A2',
      color: Color(0xFFFF86D0),
      shadowColor: Color(0xFFD866AE),
      skills: <Skill>[
        Skill(number: 13, unitNumber: 7, title: 'Shopping & Clothes', icon: '👕'),
        Skill(number: 14, unitNumber: 7, title: 'Money & Price', icon: '💰'),
      ],
    ),
    Unit(
      number: 8,
      title: 'School & Work',
      cefrLevel: 'B1',
      color: Color(0xFF5B7CFA),
      shadowColor: Color(0xFF4562D6),
      skills: <Skill>[
        Skill(number: 15, unitNumber: 8, title: 'At School & Study', icon: '🎓'),
        Skill(number: 16, unitNumber: 8, title: 'Job & Office', icon: '💼'),
      ],
    ),
    Unit(
      number: 9,
      title: 'Health & Emotion',
      cefrLevel: 'B1',
      color: Color(0xFF2BB673),
      shadowColor: Color(0xFF1F9459),
      skills: <Skill>[
        Skill(number: 17, unitNumber: 9, title: 'Body & Health', icon: '🩺'),
        Skill(number: 18, unitNumber: 9, title: 'Feelings & Emotions', icon: '😊'),
      ],
    ),
    Unit(
      number: 10,
      title: 'Conversation & Advanced',
      cefrLevel: 'B1',
      color: Color(0xFFFFC800),
      shadowColor: Color(0xFFE5A800),
      skills: <Skill>[
        Skill(number: 19, unitNumber: 10, title: 'Conversation & Questions', icon: '💬'),
        Skill(number: 20, unitNumber: 10, title: 'Exam & Advanced Sentences', icon: '🏆'),
      ],
    ),
  ];

  static Skill skill(int skillNumber) =>
      units[(skillNumber - 1) ~/ 2].skills[(skillNumber - 1) % 2];

  static Unit unitOfSkill(int skillNumber) => units[(skillNumber - 1) ~/ 2];

  // ---------------------------------------------------------------- content

  static Map<int, SkillContent>? _contentCache;

  /// Parsed word + sentence banks of one skill.
  static SkillContent contentFor(int skillNumber) {
    _contentCache ??= _loadContent();
    return _contentCache![skillNumber]!;
  }

  static Map<int, SkillContent> _loadContent() {
    final Map<int, SkillContent> map = <int, SkillContent>{};
    final List<SkillSeed> seeds = <SkillSeed>[
      ...kSeeds01to05,
      ...kSeeds06to10,
      ...kSeeds11to15,
      ...kSeeds16to20,
    ];
    for (final SkillSeed seed in seeds) {
      map[seed.skill] = SkillContent(
        skill: skill(seed.skill),
        vocab: seed.vocab.map(VocabItem.parse).toList(),
        phrases: seed.phrases.map(PhraseItem.parse).toList(),
      );
    }
    return map;
  }

  /// Questions are asked in the learner's language. English is the base for
  /// every course, except the English course itself, which uses Bangla.
  static String baseLanguageOf(String targetLanguageId) =>
      targetLanguageId == 'en' ? 'bn' : 'en';

  // ---------------------------------------------------------------- lessons

  static final Map<String, List<Lesson>> _lessonCache = <String, List<Lesson>>{};

  /// The 10 lessons of one skill for one language.
  static List<Lesson> lessonsFor(String languageId, int skillNumber) {
    return _lessonCache.putIfAbsent(
      '$languageId:$skillNumber',
      () => List<Lesson>.generate(
        Skill.lessonsPerSkill,
        (int i) => _buildLesson(languageId, skillNumber, i + 1),
      ),
    );
  }

  static Lesson lesson(String languageId, int skillNumber, int lessonNumber) =>
      lessonsFor(languageId, skillNumber)[lessonNumber - 1];

  // Every lesson holds 4 multiple choice, 2 listen, 2 fill-in and 2 match
  // questions; the order alternates between odd and even lessons.
  static const List<QuestionType> _oddPattern = <QuestionType>[
    QuestionType.multipleChoice, QuestionType.listenAndChoose,
    QuestionType.multipleChoice, QuestionType.fillInBlank,
    QuestionType.matchPairs, QuestionType.multipleChoice,
    QuestionType.listenAndChoose, QuestionType.fillInBlank,
    QuestionType.multipleChoice, QuestionType.matchPairs,
  ];

  static const List<QuestionType> _evenPattern = <QuestionType>[
    QuestionType.multipleChoice, QuestionType.multipleChoice,
    QuestionType.listenAndChoose, QuestionType.matchPairs,
    QuestionType.fillInBlank, QuestionType.listenAndChoose,
    QuestionType.multipleChoice, QuestionType.matchPairs,
    QuestionType.fillInBlank, QuestionType.multipleChoice,
  ];

  static Lesson _buildLesson(String lang, int skillNumber, int lessonNumber) {
    final SkillContent content = contentFor(skillNumber);
    final String base = baseLanguageOf(lang);
    final String langName = LanguagesData.byId(lang).name;

    final List<VocabItem> vocab = content.vocab
        .where((VocabItem v) => v.textFor(lang).isNotEmpty && v.textFor(base).isNotEmpty)
        .toList();
    final List<PhraseItem> phrases = content.phrases
        .where((PhraseItem p) => p.blankFor(lang).isNotEmpty && p.sentenceFor(base).isNotEmpty)
        .toList();

    if (vocab.length < 4) {
      return Lesson(
        languageId: lang,
        skillNumber: skillNumber,
        number: lessonNumber,
        questions: const <Question>[],
      );
    }

    // Deterministic seed: the same lesson is always generated the same way.
    final int langSeed = lang.codeUnits.fold<int>(0, (int a, int b) => a * 31 + b);
    final math.Random rng = math.Random(skillNumber * 7919 + lessonNumber * 104729 + langSeed);

    final List<QuestionType> pattern = lessonNumber.isOdd ? _oddPattern : _evenPattern;

    // Each lesson starts a little further into the word bank, so lessons
    // overlap (spaced repetition) while all words get covered.
    final int offset = ((lessonNumber - 1) * 3) % vocab.length;

    final List<Question> questions = <Question>[];
    for (int i = 0; i < Skill.questionsPerLesson; i++) {
      final int idx = (offset + i) % vocab.length;
      final String id = '$lang:$skillNumber:$lessonNumber:$i';
      QuestionType type = pattern[i];
      if (type == QuestionType.fillInBlank && phrases.isEmpty) {
        type = QuestionType.multipleChoice;
      }
      switch (type) {
        case QuestionType.multipleChoice:
          questions.add(_multipleChoice(id, vocab, idx, lang, base, langName, (lessonNumber + i) % 2 == 0, rng));
          break;
        case QuestionType.listenAndChoose:
          questions.add(_listen(id, vocab, idx, lang, base, rng));
          break;
        case QuestionType.fillInBlank:
          questions.add(_fill(id, vocab, phrases, phrases[(lessonNumber + i) % phrases.length], lang, base, rng));
          break;
        case QuestionType.matchPairs:
          questions.add(_match(id, vocab, idx, lang, base));
          break;
      }
    }

    return Lesson(
      languageId: lang,
      skillNumber: skillNumber,
      number: lessonNumber,
      questions: questions,
    );
  }

  /// Picks [count] other words whose text differs from the right answer in
  /// both languages (so a duplicate translation can never be a "wrong" option).
  static List<int> _distractors(
    List<VocabItem> vocab,
    int idx,
    String lang,
    String base,
    int count,
    math.Random rng,
  ) {
    final Set<String> seenLang = <String>{vocab[idx].textFor(lang)};
    final Set<String> seenBase = <String>{vocab[idx].textFor(base)};
    final List<int> order = List<int>.generate(vocab.length, (int i) => i)..shuffle(rng);
    final List<int> picked = <int>[];
    for (final int i in order) {
      if (i == idx) continue;
      final String t = vocab[i].textFor(lang);
      final String b = vocab[i].textFor(base);
      if (seenLang.contains(t) || seenBase.contains(b)) continue;
      seenLang.add(t);
      seenBase.add(b);
      picked.add(i);
      if (picked.length == count) break;
    }
    return picked;
  }

  static Question _multipleChoice(
    String id,
    List<VocabItem> vocab,
    int idx,
    String lang,
    String base,
    String langName,
    bool toTarget,
    math.Random rng,
  ) {
    final VocabItem item = vocab[idx];
    final List<int> others = _distractors(vocab, idx, lang, base, 3, rng);
    final String langText = item.textFor(lang);
    final String baseText = item.textFor(base);

    if (toTarget) {
      final List<String> options = <String>[langText, ...others.map((int i) => vocab[i].textFor(lang))]
        ..shuffle(rng);
      return Question.multipleChoice(
        id: id,
        prompt: 'What is "$baseText" in $langName?',
        options: options,
        correctAnswer: langText,
        speakText: langText,
      );
    }
    final List<String> options = <String>[baseText, ...others.map((int i) => vocab[i].textFor(base))]
      ..shuffle(rng);
    return Question.multipleChoice(
      id: id,
      prompt: 'What does this mean?',
      displayText: langText,
      options: options,
      correctAnswer: baseText,
      speakText: langText,
    );
  }

  static Question _listen(
    String id,
    List<VocabItem> vocab,
    int idx,
    String lang,
    String base,
    math.Random rng,
  ) {
    final String langText = vocab[idx].textFor(lang);
    final List<int> others = _distractors(vocab, idx, lang, base, 3, rng);
    final List<String> options = <String>[langText, ...others.map((int i) => vocab[i].textFor(lang))]
      ..shuffle(rng);
    return Question.listenAndChoose(
      id: id,
      prompt: 'Tap what you hear',
      speakText: langText,
      options: options,
      correctAnswer: langText,
    );
  }

  static Question _fill(
    String id,
    List<VocabItem> vocab,
    List<PhraseItem> phrases,
    PhraseItem phrase,
    String lang,
    String base,
    math.Random rng,
  ) {
    final String correct = phrase.blankFor(lang);
    final String sentence = phrase.sentenceFor(lang);

    // Wrong options: hidden words of the other sentences first, then short
    // single words from the skill's word bank.
    final List<String> pool = <String>[];
    for (final PhraseItem p in phrases) {
      pool.add(p.blankFor(lang));
    }
    pool.shuffle(rng);
    final List<String> words = <String>[];
    final int maxLength = math.max(8, correct.runes.length * 2);
    for (final VocabItem v in vocab) {
      final String w = v.textFor(lang);
      if (!w.contains(' ') && w.runes.length <= maxLength) words.add(w);
    }
    words.shuffle(rng);
    pool.addAll(words);

    final List<String> options = <String>[correct];
    for (final String w in pool) {
      if (options.length >= 4) break;
      if (w.isEmpty || w == correct || options.contains(w) || sentence.contains(w)) continue;
      options.add(w);
    }
    options.shuffle(rng);

    return Question.fillInBlank(
      id: id,
      prompt: 'Fill in the blank',
      displayText: phrase.maskedFor(lang),
      speakText: sentence,
      options: options,
      correctAnswer: correct,
      hint: phrase.sentenceFor(base),
    );
  }

  static Question _match(
    String id,
    List<VocabItem> vocab,
    int idx,
    String lang,
    String base,
  ) {
    final List<MatchPair> pairs = <MatchPair>[];
    final Set<String> seenLang = <String>{};
    final Set<String> seenBase = <String>{};
    for (int k = 0; k < vocab.length && pairs.length < 4; k++) {
      final VocabItem v = vocab[(idx + k) % vocab.length];
      final String t = v.textFor(lang);
      final String b = v.textFor(base);
      if (seenLang.contains(t) || seenBase.contains(b)) continue;
      seenLang.add(t);
      seenBase.add(b);
      pairs.add(MatchPair(t, b));
    }
    return Question.matchPairs(id: id, prompt: 'Match the pairs', pairs: pairs);
  }
}
