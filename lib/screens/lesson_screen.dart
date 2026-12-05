import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import '../models/language_model.dart';
import '../models/lesson_model.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/duo_button.dart';
import '../widgets/heart_widget.dart';
import '../widgets/progress_bar.dart';

enum _Stage { playing, outOfHearts, complete }

enum _OptionState { idle, selected, correct, wrong, dimmed }

/// Text direction of a word, detected from its characters (so Arabic / Urdu
/// words are shown right-to-left even when the rest of the screen is LTR).
TextDirection _directionOf(String text) {
  for (final int r in text.runes) {
    if ((r >= 0x0600 && r <= 0x06FF) ||
        (r >= 0x0750 && r <= 0x077F) ||
        (r >= 0xFB50 && r <= 0xFDFF) ||
        (r >= 0xFE70 && r <= 0xFEFF)) {
      return TextDirection.rtl;
    }
  }
  return TextDirection.ltr;
}

/// One lesson: 10 mixed questions (multiple choice, listen & choose,
/// fill in the blank, match pairs) with hearts, XP and a celebration.
class LessonScreen extends StatefulWidget {
  final Language language;
  final int skillNumber;
  final int lessonNumber;

  const LessonScreen({
    super.key,
    required this.language,
    required this.skillNumber,
    required this.lessonNumber,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> with SingleTickerProviderStateMixin {
  final StorageService _store = StorageService.instance;

  late final Lesson _lesson;
  late final AnimationController _shake;

  _Stage _stage = _Stage.playing;
  bool _pendingAdvance = false;

  int _index = 0;
  int _correct = 0;
  int _heartsLost = 0;
  int _xp = 0;

  // Answer state of the current question.
  String? _selected;
  bool _checked = false;
  bool _wasCorrect = false;

  // Match-pairs state.
  List<String> _rightOptions = <String>[];
  String? _selLeft;
  String? _selRight;
  String? _wrongLeft;
  String? _wrongRight;
  final Set<String> _matched = <String>{};
  bool _matchMistake = false;

  Question get _q => _lesson.questions[_index];

  @override
  void initState() {
    super.initState();
    _lesson = CurriculumData.lesson(
      widget.language.id,
      widget.skillNumber,
      widget.lessonNumber,
    );
    _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    if (_lesson.questions.isNotEmpty) _prepareQuestion();
    if (_store.hearts <= 0) _stage = _Stage.outOfHearts;
  }

  @override
  void dispose() {
    _shake.dispose();
    TtsService.instance.stop();
    super.dispose();
  }

  // ------------------------------------------------------------ question flow

  void _prepareQuestion() {
    _selected = null;
    _checked = false;
    _wasCorrect = false;
    _selLeft = null;
    _selRight = null;
    _wrongLeft = null;
    _wrongRight = null;
    _matched.clear();
    _matchMistake = false;

    final Question q = _q;
    if (q.type == QuestionType.matchPairs) {
      _rightOptions = q.pairs.map((MatchPair p) => p.right).toList()
        ..shuffle(math.Random(_index * 31 + _lesson.number));
    }
    if (q.type == QuestionType.listenAndChoose) {
      Future<void>.delayed(const Duration(milliseconds: 400), () {
        if (mounted && _stage == _Stage.playing && identical(_q, q)) _playAudio();
      });
    }
  }

  void _playAudio({bool slow = false}) {
    final String? text = _q.speakText;
    if (text == null) return;
    TtsService.instance.speak(text, widget.language.ttsLocale, rate: slow ? 0.3 : 0.5);
  }

  void _check() {
    final String? answer = _selected;
    if (answer == null || _checked) return;
    final Question q = _q;
    final bool ok = q.isCorrect(answer);
    setState(() {
      _checked = true;
      _wasCorrect = ok;
    });
    if (ok) {
      _correct++;
      _xp += StorageService.xpPerCorrect;
      _store.addXp(StorageService.xpPerCorrect);
      SoundService.instance.playCorrect();
    } else {
      _onWrong();
    }
    // Read the right answer aloud after the learner has answered.
    if (q.type != QuestionType.listenAndChoose && q.speakText != null) {
      TtsService.instance.speak(q.speakText!, widget.language.ttsLocale);
    }
  }

  void _onWrong() {
    _heartsLost++;
    _store.loseHeart();
    _shake.forward(from: 0);
    SoundService.instance.playWrong();
  }

  void _continue() {
    TtsService.instance.stop();
    if (_store.hearts <= 0 && !_wasCorrect) {
      setState(() {
        _stage = _Stage.outOfHearts;
        _pendingAdvance = true;
      });
      return;
    }
    _advance();
  }

  void _advance() {
    if (_index + 1 >= _lesson.questions.length) {
      _finish();
      return;
    }
    setState(() {
      _stage = _Stage.playing;
      _index++;
      _prepareQuestion();
    });
  }

  void _finish() {
    _store.completeLesson(widget.language.id, widget.skillNumber, widget.lessonNumber);
    SoundService.instance.playDone();
    setState(() => _stage = _Stage.complete);
  }

  void _refillHearts() {
    _store.refillHearts();
    if (_pendingAdvance) {
      _pendingAdvance = false;
      _advance();
    } else {
      setState(() => _stage = _Stage.playing);
    }
  }

  void _restart() {
    if (_store.hearts <= 0) _store.refillHearts();
    setState(() {
      _stage = _Stage.playing;
      _pendingAdvance = false;
      _index = 0;
      _correct = 0;
      _heartsLost = 0;
      _xp = 0;
      _prepareQuestion();
    });
  }

  Future<void> _confirmQuit() async {
    final bool? quit = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Quit lesson?'),
        content: const Text('Your progress in this lesson will be lost.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('KEEP LEARNING'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('QUIT', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (quit == true && mounted) Navigator.of(context).pop();
  }

  // ----------------------------------------------------------- match pairs

  void _tapLeft(String left) {
    if (_checked || _matched.contains(left)) return;
    setState(() => _selLeft = left);
    _tryPair();
  }

  void _tapRight(String right) {
    if (_checked || _matched.contains(_leftFor(right))) return;
    setState(() => _selRight = right);
    _tryPair();
  }

  String? _leftFor(String right) {
    for (final MatchPair p in _q.pairs) {
      if (p.right == right) return p.left;
    }
    return null;
  }

  void _tryPair() {
    final String? left = _selLeft;
    final String? right = _selRight;
    if (left == null || right == null) return;

    if (_leftFor(right) == left) {
      SoundService.instance.playCorrect();
      TtsService.instance.speak(left, widget.language.ttsLocale);
      setState(() {
        _matched.add(left);
        _selLeft = null;
        _selRight = null;
        if (_matched.length == _q.pairs.length) {
          _checked = true;
          _wasCorrect = !_matchMistake;
          if (_wasCorrect) {
            _correct++;
            _xp += StorageService.xpPerCorrect;
            _store.addXp(StorageService.xpPerCorrect);
          }
        }
      });
      return;
    }

    // Wrong pair: shake, lose one heart (once per question) and flash red.
    setState(() {
      _wrongLeft = left;
      _wrongRight = right;
    });
    _shake.forward(from: 0);
    SoundService.instance.playWrong();
    if (!_matchMistake) {
      _matchMistake = true;
      _heartsLost++;
      _store.loseHeart();
      if (_store.hearts <= 0) {
        setState(() {
          _checked = true;
          _wasCorrect = false;
        });
      }
    }
    Future<void>.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _wrongLeft = null;
        _wrongRight = null;
        _selLeft = null;
        _selRight = null;
      });
    });
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    if (_lesson.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lesson')),
        body: const Center(child: Text('This lesson has no questions yet.')),
      );
    }
    return PopScope(
      canPop: _stage != _Stage.playing,
      onPopInvoked: (bool didPop) {
        if (!didPop) _confirmQuit();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(child: _buildStage()),
      ),
    );
  }

  Widget _buildStage() {
    switch (_stage) {
      case _Stage.playing:
        return _buildPlaying();
      case _Stage.outOfHearts:
        return _buildOutOfHearts();
      case _Stage.complete:
        return _buildComplete();
    }
  }

  Widget _buildPlaying() {
    final Question q = _q;
    return Column(
      children: <Widget>[
        _topBar(),
        Expanded(
          child: AnimatedBuilder(
            animation: _shake,
            builder: (BuildContext context, Widget? child) {
              final double dx = math.sin(_shake.value * math.pi * 6) * 10 * (1 - _shake.value);
              return Transform.translate(offset: Offset(dx, 0), child: child);
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: _questionBody(q),
            ),
          ),
        ),
        _bottomPanel(q),
      ],
    );
  }

  Widget _topBar() {
    final int answered = _index + (_checked ? 1 : 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: <Widget>[
          IconButton(
            icon: const Icon(Icons.close_rounded, color: AppColors.textLight, size: 30),
            onPressed: _confirmQuit,
          ),
          Expanded(child: DuoProgressBar(value: answered / _lesson.questions.length)),
          const SizedBox(width: 14),
          ListenableBuilder(
            listenable: _store,
            builder: (BuildContext context, Widget? child) => HeartWidget(hearts: _store.hearts),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------- question views

  Widget _questionBody(Question q) {
    final List<Widget> children = <Widget>[
      const SizedBox(height: 12),
      Text(q.prompt, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      const SizedBox(height: 18),
    ];

    switch (q.type) {
      case QuestionType.multipleChoice:
        if (q.displayText != null) {
          children.add(_wordCard(q.displayText!, q.speakText));
          children.add(const SizedBox(height: 18));
        }
        children.addAll(_optionList(q));
        break;
      case QuestionType.listenAndChoose:
        children.add(_listenButtons());
        children.add(const SizedBox(height: 24));
        children.addAll(_optionList(q));
        break;
      case QuestionType.fillInBlank:
        children.add(_sentenceCard(q));
        if (q.hint != null) {
          children.add(const SizedBox(height: 10));
          children.add(Text(
            q.hint!,
            style: const TextStyle(
              color: AppColors.textMid,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ));
        }
        children.add(const SizedBox(height: 20));
        children.addAll(_optionList(q));
        break;
      case QuestionType.matchPairs:
        children.add(_matchBody(q));
        break;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }

  Widget _wordCard(String text, String? speak) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppDecor.card(depthColor: AppColors.border),
      child: Row(
        children: <Widget>[
          if (speak != null)
            InkWell(
              onTap: _playAudio,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.blue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.volume_up_rounded, color: Colors.white),
              ),
            ),
          if (speak != null) const SizedBox(width: 14),
          Expanded(
            child: Directionality(
              textDirection: _directionOf(text),
              child: Text(
                text,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listenButtons() {
    return Row(
      children: <Widget>[
        InkWell(
          onTap: _playAudio,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 110,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const <BoxShadow>[
                BoxShadow(color: AppColors.blueDark, offset: Offset(0, 5)),
              ],
            ),
            child: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 52),
          ),
        ),
        const SizedBox(width: 14),
        InkWell(
          onTap: () => _playAudio(slow: true),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 72,
            height: 72,
            decoration: AppDecor.card(depthColor: AppColors.border, radius: 20),
            alignment: Alignment.center,
            child: const Text('🐢', style: TextStyle(fontSize: 32)),
          ),
        ),
      ],
    );
  }

  Widget _sentenceCard(Question q) {
    final String text = q.displayText ?? '';
    final List<String> parts = text.split(Question.blank);
    final String before = parts.isNotEmpty ? parts.first : '';
    final String after = parts.length > 1 ? parts.sublist(1).join(Question.blank) : '';

    final Color blankColor = !_checked
        ? AppColors.blue
        : (_wasCorrect ? AppColors.greenDark : AppColors.redDark);
    final String blankText = _checked
        ? q.correctAnswer
        : (_selected ?? '\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppDecor.card(depthColor: AppColors.border),
      child: Directionality(
        textDirection: _directionOf(text),
        child: Text.rich(
          TextSpan(
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.5,
              color: AppColors.textDark,
            ),
            children: <InlineSpan>[
              TextSpan(text: before),
              TextSpan(
                text: ' $blankText ',
                style: TextStyle(
                  color: blankColor,
                  decoration: TextDecoration.underline,
                  decorationColor: blankColor,
                  decorationThickness: 2,
                ),
              ),
              TextSpan(text: after),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _optionList(Question q) {
    return q.options.map((String option) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _OptionTile(
          text: option,
          state: _optionState(option, q),
          onTap: _checked ? null : () => setState(() => _selected = option),
        ),
      );
    }).toList();
  }

  _OptionState _optionState(String option, Question q) {
    if (!_checked) {
      return _selected == option ? _OptionState.selected : _OptionState.idle;
    }
    if (option == q.correctAnswer) return _OptionState.correct;
    if (_selected == option) return _OptionState.wrong;
    return _OptionState.dimmed;
  }

  Widget _matchBody(Question q) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            children: q.pairs.map((MatchPair p) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _OptionTile(
                  text: p.left,
                  state: _matched.contains(p.left)
                      ? _OptionState.correct
                      : _wrongLeft == p.left
                          ? _OptionState.wrong
                          : _selLeft == p.left
                              ? _OptionState.selected
                              : _OptionState.idle,
                  onTap: () => _tapLeft(p.left),
                  compact: true,
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            children: _rightOptions.map((String right) {
              final bool matched = _matched.contains(_leftFor(right));
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _OptionTile(
                  text: right,
                  state: matched
                      ? _OptionState.correct
                      : _wrongRight == right
                          ? _OptionState.wrong
                          : _selRight == right
                              ? _OptionState.selected
                              : _OptionState.idle,
                  onTap: () => _tapRight(right),
                  compact: true,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------- bottom panel

  Widget _bottomPanel(Question q) {
    if (!_checked) {
      final bool isMatch = q.type == QuestionType.matchPairs;
      final bool enabled = !isMatch && _selected != null;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: DuoButton(
          label: isMatch ? 'MATCH ALL PAIRS' : 'CHECK',
          onPressed: enabled ? _check : null,
        ),
      );
    }

    final bool ok = _wasCorrect;
    final bool isMatch = q.type == QuestionType.matchPairs;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      color: ok ? AppColors.greenLight : AppColors.redLight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: ok ? AppColors.greenDark : AppColors.redDark,
                size: 34,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      ok ? 'Correct!' : (isMatch ? 'Not quite' : 'Correct answer:'),
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: ok ? AppColors.greenDark : AppColors.redDark,
                      ),
                    ),
                    if (ok)
                      const Text(
                        '+10 XP',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.greenDark,
                        ),
                      )
                    else
                      Directionality(
                        textDirection: _directionOf(q.correctAnswer),
                        child: Text(
                          isMatch ? 'Review these pairs again soon.' : q.correctAnswer,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.redDark,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DuoButton(
            label: 'CONTINUE',
            onPressed: _continue,
            color: ok ? AppColors.green : AppColors.red,
            depthColor: ok ? AppColors.greenDark : AppColors.redDark,
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------ out of hearts view

  Widget _buildOutOfHearts() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Text('💔', style: TextStyle(fontSize: 96)),
          const SizedBox(height: 16),
          const Text(
            'Out of Hearts',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'You made too many mistakes.\nRefill your hearts to keep learning!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textMid,
            ),
          ),
          const SizedBox(height: 32),
          DuoButton(
            label: 'REFILL HEARTS',
            icon: Icons.favorite_rounded,
            color: AppColors.red,
            depthColor: AppColors.redDark,
            onPressed: _refillHearts,
          ),
          const SizedBox(height: 14),
          DuoButton.outlined(
            label: 'QUIT',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------- complete view

  Widget _buildComplete() {
    final double accuracy = _lesson.questions.isEmpty
        ? 0
        : _correct / _lesson.questions.length * 100;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: <Widget>[
          const Spacer(),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.elasticOut,
            builder: (BuildContext context, double value, Widget? child) =>
                Transform.scale(scale: value, child: child),
            child: const Text('🎉', style: TextStyle(fontSize: 100)),
          ),
          const SizedBox(height: 12),
          const Text(
            'Lesson Complete!',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.gold),
          ),
          const SizedBox(height: 6),
          Text(
            '${widget.language.flag} ${widget.language.name} · Lesson ${widget.lessonNumber}',
            style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textMid),
          ),
          const SizedBox(height: 28),
          Row(
            children: <Widget>[
              _resultBox('XP EARNED', '+$_xp', AppColors.gold, Icons.bolt_rounded),
              const SizedBox(width: 10),
              _resultBox(
                'ACCURACY',
                '${accuracy.round()}%',
                AppColors.green,
                Icons.gps_fixed_rounded,
              ),
              const SizedBox(width: 10),
              _resultBox('HEARTS LOST', '$_heartsLost', AppColors.red, Icons.heart_broken_rounded),
            ],
          ),
          const Spacer(),
          DuoButton(label: 'CONTINUE', onPressed: () => Navigator.of(context).pop()),
          const SizedBox(height: 12),
          DuoButton.outlined(label: 'PRACTICE AGAIN', onPressed: _restart),
        ],
      ),
    );
  }

  Widget _resultBox(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: <Widget>[
              Container(
                width: double.infinity,
                color: color,
                padding: const EdgeInsets.symmetric(vertical: 5),
                alignment: Alignment.center,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: <Widget>[
                    Icon(icon, color: color, size: 26),
                    Text(
                      value,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tappable answer option (also used for the match-pairs tiles).
class _OptionTile extends StatelessWidget {
  final String text;
  final _OptionState state;
  final VoidCallback? onTap;
  final bool compact;

  const _OptionTile({
    required this.text,
    required this.state,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color border = AppColors.border;
    Color fill = Colors.white;
    Color depth = AppColors.border;
    Color textColor = AppColors.textDark;

    switch (state) {
      case _OptionState.idle:
        break;
      case _OptionState.selected:
        border = AppColors.blue;
        fill = AppColors.blueLight;
        depth = AppColors.blue;
        textColor = AppColors.blueDark;
        break;
      case _OptionState.correct:
        border = AppColors.green;
        fill = AppColors.greenLight;
        depth = AppColors.green;
        textColor = AppColors.greenDark;
        break;
      case _OptionState.wrong:
        border = AppColors.red;
        fill = AppColors.redLight;
        depth = AppColors.red;
        textColor = AppColors.redDark;
        break;
      case _OptionState.dimmed:
        textColor = AppColors.textLight;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        constraints: BoxConstraints(minHeight: compact ? 64 : 60),
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 18, vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 2),
          boxShadow: <BoxShadow>[BoxShadow(color: depth, offset: const Offset(0, 3))],
        ),
        child: Directionality(
          textDirection: _directionOf(text),
          child: Text(
            text,
            textAlign: compact ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontSize: compact ? 17 : 19,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
