import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/talking_scenarios.dart';
import '../models/language_model.dart';
import '../models/talking_model.dart';
import '../services/sound_service.dart';
import '../services/speech_service.dart';
import '../services/storage_service.dart';
import '../services/talking_evaluator.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/duo_button.dart';
import '../widgets/progress_bar.dart';

enum _Phase { aiSpeaking, ready, listening, feedback, finished }

/// The Live Talking conversation (WhatsApp-style chat).
///
/// 1. The AI tutor speaks a sentence (flutter_tts) and shows it as a bubble.
/// 2. The learner taps the mic and answers (speech_to_text, partial results).
/// 3. The answer is scored 0-100 with Word Error Rate + Levenshtein.
/// 4. Correct words turn green, wrong words red; > 70 earns +20 XP.
///
/// A [scenario] of null starts Free Talk: the tutor just keeps asking
/// questions and the learner answers freely.
class LiveTalkingScreen extends StatefulWidget {
  final Language language;
  final TalkingScenario? scenario;
  final Difficulty difficulty;

  const LiveTalkingScreen({
    super.key,
    required this.language,
    required this.scenario,
    required this.difficulty,
  });

  @override
  State<LiveTalkingScreen> createState() => _LiveTalkingScreenState();
}

class _LiveTalkingScreenState extends State<LiveTalkingScreen>
    with SingleTickerProviderStateMixin {
  final TtsService _tts = TtsService.instance;
  final SpeechService _speech = SpeechService.instance;
  final StorageService _store = StorageService.instance;
  final ScrollController _scroll = ScrollController();
  final List<TalkingMessage> _messages = <TalkingMessage>[];

  late final AnimationController _wave;
  late TalkingSession _session;
  late List<FreeTalkPrompt> _freePrompts;

  _Phase _phase = _Phase.aiSpeaking;
  PronunciationResult? _lastResult;
  String _feedbackNote = '';
  TalkingSummary? _summary;
  int _msgCounter = 0;
  int _freeIndex = 0;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    _wave = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))
      ..repeat();
    _freePrompts = TalkingScenarios.freeTalkFor(widget.language.id);
    _resetSession();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkVoice();
      _aiTurn();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _wave.dispose();
    _scroll.dispose();
    _tts.stop();
    _speech.cancel();
    super.dispose();
  }

  // ------------------------------------------------------------ session flow

  void _resetSession() {
    final TalkingScenario? scenario = widget.scenario;
    _session = TalkingSession(
      languageId: widget.language.id,
      difficulty: widget.difficulty,
      scenario: scenario,
      turns: scenario == null
          ? const <DialogueTurn>[]
          : scenario.turnsFor(widget.language.id, widget.difficulty),
    );
    _messages.clear();
    _freeIndex = 0;
    _summary = null;
    _lastResult = null;
    _feedbackNote = '';
    _phase = _Phase.aiSpeaking;
  }

  void _talkAgain() {
    setState(_resetSession);
    _aiTurn();
  }

  Future<void> _checkVoice() async {
    final bool ok = await _tts.isAvailable(widget.language.ttsLocale);
    if (!ok && mounted) {
      _snack(
        'The ${widget.language.name} voice may not be installed. '
        'Add it in Android Settings > Text-to-speech.',
      );
    }
  }

  /// The tutor says the next sentence.
  Future<void> _aiTurn() async {
    if (_disposed || !mounted) return;

    final String text;
    final String translation;
    if (_session.isFreeTalk) {
      if (_freePrompts.isEmpty) {
        _finish();
        return;
      }
      final FreeTalkPrompt p = _freePrompts[_freeIndex % _freePrompts.length];
      text = p.text;
      translation = p.translation;
    } else {
      final DialogueTurn? turn = _session.currentTurn;
      if (turn == null) {
        _finish();
        return;
      }
      text = turn.aiText;
      translation = turn.aiTranslation;
    }

    setState(() {
      _phase = _Phase.aiSpeaking;
      _lastResult = null;
      _feedbackNote = '';
      _messages.add(TalkingMessage(
        id: 'm${_msgCounter++}',
        isAi: true,
        text: text,
        translation: translation,
        time: DateTime.now(),
      ));
    });
    _scrollToEnd();

    await _tts.speak(text, widget.language.ttsLocale, rate: 0.45);
    if (_disposed || !mounted) return;
    // The learner may already have tapped the mic to skip the tutor.
    if (_phase == _Phase.aiSpeaking) setState(() => _phase = _Phase.ready);
  }

  Future<void> _onMic() async {
    if (_disposed || _phase == _Phase.finished) return;
    if (_phase == _Phase.listening) {
      await _speech.stop(); // the final text still arrives in _onFinalSpeech
      return;
    }
    if (_phase == _Phase.feedback && (_lastResult?.passed ?? false)) return;

    await _tts.stop();

    final MicPermission permission = await _speech.ensureMicPermission();
    if (permission != MicPermission.granted) {
      if (mounted) _showMicDialog(permission == MicPermission.permanentlyDenied);
      return;
    }
    final bool available = await _speech.initialize();
    if (!available) {
      _snack('Speech recognition is not available on this device.');
      if (mounted) setState(() => _phase = _Phase.ready);
      return;
    }

    if (!mounted) return;
    setState(() => _phase = _Phase.listening);
    final bool started = await _speech.start(
      localeId: widget.language.sttLocale,
      onFinal: _onFinalSpeech,
    );
    if (!started && mounted) {
      setState(() => _phase = _Phase.ready);
      _snack('Could not start listening. Please try again.');
    }
  }

  void _onFinalSpeech(String text) {
    if (_disposed || !mounted) return;
    final String heard = text.trim();
    if (heard.isEmpty) {
      setState(() => _phase = _Phase.ready);
      _snack("I didn't hear anything. Tap the mic and try again.");
      return;
    }
    if (_session.isFreeTalk) {
      _handleFree(heard);
    } else {
      _handleGuided(heard);
    }
  }

  Future<void> _handleGuided(String heard) async {
    final DialogueTurn? turn = _session.currentTurn;
    if (turn == null) return;

    final PronunciationResult result = TalkingEvaluator.evaluate(
      expected: turn.expected,
      recognized: heard,
      languageId: widget.language.id,
    );

    setState(() {
      _lastResult = result;
      _phase = _Phase.feedback;
      _messages.add(TalkingMessage(
        id: 'm${_msgCounter++}',
        isAi: false,
        text: heard,
        result: result,
        time: DateTime.now(),
      ));
    });
    _scrollToEnd();

    if (result.passed) {
      final int gained = _session.completeSentence(
        result,
        learnedWords: TalkingEvaluator.keyWords(turn.expected, widget.language.id),
      );
      if (gained > 0) _store.addXp(gained);
      SoundService.instance.playCorrect();
      await Future<void>.delayed(const Duration(milliseconds: 1900));
      if (_disposed || !mounted) return;
      if (_session.isFinished) {
        _finish();
      } else {
        _aiTurn();
      }
    } else {
      SoundService.instance.playWrong();
    }
  }

  Future<void> _handleFree(String heard) async {
    final PronunciationResult result = TalkingEvaluator.evaluateFree(
      recognized: heard,
      languageId: widget.language.id,
    );

    setState(() {
      _lastResult = result;
      _phase = _Phase.feedback;
      _feedbackNote = result.passed
          ? (result.score > 80 ? 'Excellent!' : 'Good job!')
          : 'Try answering with a full sentence.';
      _messages.add(TalkingMessage(
        id: 'm${_msgCounter++}',
        isAi: false,
        text: heard,
        result: result,
        time: DateTime.now(),
      ));
    });
    _scrollToEnd();

    if (result.passed) {
      final int gained = _session.completeSentence(
        result,
        learnedWords: TalkingEvaluator.keyWords(heard, widget.language.id),
      );
      if (gained > 0) _store.addXp(gained);
      SoundService.instance.playCorrect();
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      if (_disposed || !mounted) return;
      _freeIndex++;
      _aiTurn();
    } else {
      SoundService.instance.playWrong();
    }
  }

  void _listenAgain() {
    final DialogueTurn? turn = _session.currentTurn;
    if (turn == null) return;
    _tts.speak(turn.expected, widget.language.ttsLocale, rate: 0.4);
  }

  void _tryAgain() {
    setState(() => _phase = _Phase.ready);
    _onMic();
  }

  /// Gives up on the current sentence (no XP) and moves on.
  void _skip() {
    final PronunciationResult? result = _lastResult;
    if (result != null) _session.completeSentence(result);
    if (_session.isFinished) {
      _finish();
    } else {
      _aiTurn();
    }
  }

  void _finish() {
    _tts.stop();
    _speech.cancel();
    final TalkingSummary summary = _session.buildSummary();
    SoundService.instance.playDone();
    if (!mounted) return;
    setState(() {
      _summary = summary;
      _phase = _Phase.finished;
    });
  }

  // ------------------------------------------------------------- helpers

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _showMicDialog(bool permanentlyDenied) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Microphone needed'),
        content: Text(
          permanentlyDenied
              ? 'Microphone access is turned off for Learnify. Enable it in Settings to practise speaking.'
              : 'Learnify needs the microphone to hear you speak. Please allow access.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('NOT NOW'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (permanentlyDenied) {
                await openAppSettings();
              } else {
                _onMic();
              }
            },
            child: Text(permanentlyDenied ? 'OPEN SETTINGS' : 'ALLOW'),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFECE5DD),
      appBar: AppBar(
        title: Text('${widget.language.flag} ${widget.scenario?.title ?? 'Free Talk'}'),
        actions: <Widget>[
          if (_session.isFreeTalk && _phase != _Phase.finished)
            TextButton(onPressed: _finish, child: const Text('FINISH')),
        ],
      ),
      body: _phase == _Phase.finished ? _buildSummary() : _buildChat(),
    );
  }

  Widget _buildChat() {
    return Column(
      children: <Widget>[
        _tutorHeader(),
        if (!_session.isFreeTalk)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: DuoProgressBar(value: _session.progress, height: 10, color: AppColors.blue),
          ),
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            itemCount: _messages.length,
            itemBuilder: (BuildContext context, int index) => _bubble(_messages[index]),
          ),
        ),
        _bottomPanel(),
      ],
    );
  }

  Widget _tutorHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: ValueListenableBuilder<bool>(
        valueListenable: _tts.isSpeaking,
        builder: (BuildContext context, bool speaking, Widget? child) {
          final bool listening = _phase == _Phase.listening;
          final String status = speaking
              ? 'Speaking…'
              : listening
                  ? 'Listening…'
                  : 'Your turn';
          return Row(
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 54,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.greenLight,
                  border: Border.all(
                    color: speaking ? AppColors.green : AppColors.border,
                    width: speaking ? 4 : 2,
                  ),
                ),
                child: const Text('🤖', style: TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Learnify Tutor',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                    ),
                    Row(
                      children: <Widget>[
                        Text(
                          status,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: speaking || listening ? AppColors.green : AppColors.textMid,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _Waveform(
                          animation: _wave,
                          active: speaking,
                          bars: 5,
                          maxHeight: 16,
                          color: AppColors.green,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _levelChip(),
            ],
          );
        },
      ),
    );
  }

  Widget _levelChip() {
    final String label = _session.isFreeTalk
        ? 'Free'
        : '${math.min(_session.turnIndex + 1, math.max(1, _session.turns.length))}/${_session.turns.length}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.blueLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${widget.difficulty.cefr} · $label',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: AppColors.blueDark,
          fontSize: 12,
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- bubbles

  Widget _bubble(TalkingMessage m) {
    final bool ai = m.isAi;
    final Language lang = widget.language;
    final String separator = (lang.id == 'zh' || lang.id == 'ja') ? '' : ' ';

    final Widget content;
    if (ai) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Directionality(
            textDirection: lang.textDirection,
            child: Text(
              m.text,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          if (m.translation != null && m.translation!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                m.translation!,
                style: const TextStyle(
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: AppColors.textMid,
                ),
              ),
            ),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => _tts.speak(m.text, lang.ttsLocale, rate: 0.45),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(Icons.volume_up_rounded, size: 20, color: AppColors.blue),
            ),
          ),
        ],
      );
    } else {
      final PronunciationResult? r = m.result;
      // Guided answers show the expected words coloured green / red.
      final List<WordResult> words =
          (r != null && !_session.isFreeTalk) ? r.words : const <WordResult>[];
      final bool colored = words.isNotEmpty;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Directionality(
            textDirection: lang.textDirection,
            child: colored
                ? Text.rich(
                    TextSpan(
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                      children: <InlineSpan>[
                        for (int i = 0; i < words.length; i++)
                          TextSpan(
                            text: words[i].word + (i == words.length - 1 ? '' : separator),
                            style: TextStyle(
                              color: words[i].isCorrect
                                  ? const Color(0xFF2E7D32)
                                  : AppColors.red,
                              decoration: words[i].isCorrect
                                  ? TextDecoration.none
                                  : TextDecoration.underline,
                            ),
                          ),
                      ],
                    ),
                  )
                : Text(
                    m.text,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
          ),
          if (colored)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Directionality(
                textDirection: lang.textDirection,
                child: Text(
                  'You said: ${m.text}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMid),
                ),
              ),
            ),
          if (r != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${r.score}%',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  color: r.passed ? const Color(0xFF2E7D32) : AppColors.red,
                ),
              ),
            ),
        ],
      );
    }

    return Align(
      alignment: ai ? Alignment.centerLeft : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          decoration: BoxDecoration(
            color: ai ? Colors.white : const Color(0xFFDCF8C6),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(ai ? 4 : 16),
              topRight: Radius.circular(ai ? 16 : 4),
              bottomLeft: const Radius.circular(16),
              bottomRight: const Radius.circular(16),
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: Color(0x1A000000), blurRadius: 2, offset: Offset(0, 1)),
            ],
          ),
          child: content,
        ),
      ),
    );
  }

  // ------------------------------------------------------------ bottom panel

  Widget _bottomPanel() {
    final double maxHeight = MediaQuery.of(context).size.height * 0.5;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (_phase != _Phase.feedback) _hintCard(),
                if (_phase == _Phase.feedback && _lastResult != null) _feedbackCard(_lastResult!),
                if (_phase == _Phase.listening) _listeningArea(),
                if (!(_phase == _Phase.feedback)) _micButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// What the learner should say, depending on the difficulty.
  Widget _hintCard() {
    final DialogueTurn? turn = _session.currentTurn;
    if (turn == null || _session.isFreeTalk) {
      if (_session.isFreeTalk) {
        return const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text(
            'Free Talk: answer the tutor in your own words.',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textMid),
          ),
        );
      }
      return const SizedBox.shrink();
    }

    final Difficulty d = widget.difficulty;
    final Language lang = widget.language;
    final List<Widget> lines = <Widget>[];

    if (d.showExpectedText) {
      lines.add(const Text(
        'SAY THIS',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.blueDark),
      ));
      lines.add(Directionality(
        textDirection: lang.textDirection,
        child: Text(
          turn.expected,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
        ),
      ));
    } else if (d.showTranslationHint) {
      lines.add(Text(
        'SAY IN ${lang.name.toUpperCase()}',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: AppColors.blueDark,
        ),
      ));
    } else {
      lines.add(const Text(
        'ANSWER FROM MEMORY',
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.blueDark),
      ));
    }
    if (d.showTranslationHint) {
      lines.add(Text(
        turn.expectedTranslation,
        style: TextStyle(
          fontSize: d.showExpectedText ? 13 : 17,
          fontWeight: d.showExpectedText ? FontWeight.w600 : FontWeight.w800,
          fontStyle: FontStyle.italic,
          color: AppColors.textMid,
        ),
      ));
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: AppDecor.card(
        radius: 16,
        color: AppColors.blueLight,
        borderColor: AppColors.blue,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines),
    );
  }

  Widget _feedbackCard(PronunciationResult result) {
    final bool passed = result.passed;
    final bool free = _session.isFreeTalk;
    final Color color = passed ? AppColors.greenDark : AppColors.redDark;
    final String title = free ? _feedbackNote : result.feedback;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: passed ? AppColors.greenLight : AppColors.redLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(passed ? Icons.check_circle_rounded : Icons.error_rounded, color: color, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Directionality(
                  textDirection: free ? TextDirection.ltr : widget.language.textDirection,
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color),
                  ),
                ),
              ),
              if (passed)
                Text(
                  '+${TalkingSession.xpPerSentence} XP',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.greenDark,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Score: ${result.score} / 100',
            style: TextStyle(fontWeight: FontWeight.w800, color: color),
          ),
          if (!passed) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                if (!free) ...<Widget>[
                  Expanded(
                    child: DuoButton(
                      label: 'LISTEN',
                      icon: Icons.volume_up_rounded,
                      color: AppColors.blue,
                      depthColor: AppColors.blueDark,
                      onPressed: _listenAgain,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: DuoButton(
                    label: 'TRY AGAIN',
                    icon: Icons.mic_rounded,
                    onPressed: _tryAgain,
                  ),
                ),
              ],
            ),
            if (!free)
              Align(
                alignment: Alignment.center,
                child: TextButton(onPressed: _skip, child: const Text('SKIP THIS SENTENCE')),
              ),
          ],
        ],
      ),
    );
  }

  Widget _listeningArea() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: <Widget>[
          _Waveform(
            animation: _wave,
            level: _speech.soundLevel,
            active: true,
            bars: 28,
            maxHeight: 40,
            color: AppColors.green,
          ),
          const SizedBox(height: 10),
          // Only this small widget rebuilds while the learner talks.
          ValueListenableBuilder<String>(
            valueListenable: _speech.transcript,
            builder: (BuildContext context, String text, Widget? child) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: AppDecor.card(radius: 14, color: AppColors.surface),
                child: Directionality(
                  textDirection: widget.language.textDirection,
                  child: Text(
                    text.isEmpty ? 'Listening…' : text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: text.isEmpty ? AppColors.textLight : AppColors.textDark,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _micButton() {
    final bool listening = _phase == _Phase.listening;
    final String label = listening
        ? 'Listening… tap to stop'
        : _phase == _Phase.aiSpeaking
            ? 'Tutor is speaking… tap to skip'
            : 'Tap to speak';
    return Column(
      children: <Widget>[
        GestureDetector(
          onTap: _onMic,
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: listening ? AppColors.red : AppColors.green,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: listening ? AppColors.redDark : AppColors.greenDark,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              listening ? Icons.stop_rounded : Icons.mic_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textMid),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- summary

  Widget _buildSummary() {
    final TalkingSummary s = _summary ??
        TalkingSummary(
          languageId: widget.language.id,
          scenarioTitle: widget.scenario?.title ?? 'Free Talk',
          totalSentences: 0,
          averageScore: 0,
          pronunciationScore: 0,
          xpEarned: 0,
          newWordsLearned: 0,
        );
    final double tileWidth = (MediaQuery.of(context).size.width - 32 - 12) / 2;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const SizedBox(height: 8),
        const Center(child: Text('🎉', style: TextStyle(fontSize: 72))),
        const Center(
          child: Text(
            'Great practice!',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
        ),
        Center(
          child: Text(
            '${widget.language.flag} ${widget.language.name} · ${s.scenarioTitle}',
            style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textMid),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            _summaryTile(tileWidth, 'Sentences', '${s.totalSentences}', Icons.chat_rounded, AppColors.blue),
            _summaryTile(tileWidth, 'Average score', '${s.averageScore}%', Icons.star_rounded, AppColors.gold),
            _summaryTile(tileWidth, 'Pronunciation', '${s.pronunciationScore}%', Icons.record_voice_over_rounded, AppColors.green),
            _summaryTile(tileWidth, 'XP earned', '+${s.xpEarned}', Icons.bolt_rounded, AppColors.orange),
            _summaryTile(tileWidth, 'New words', '${s.newWordsLearned}', Icons.menu_book_rounded, AppColors.purple),
          ],
        ),
        const SizedBox(height: 24),
        DuoButton(label: 'TALK AGAIN', icon: Icons.replay_rounded, onPressed: _talkAgain),
        const SizedBox(height: 12),
        DuoButton.outlined(
          label: 'BACK TO HOME',
          icon: Icons.home_rounded,
          onPressed: () => Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst),
        ),
      ],
    );
  }

  Widget _summaryTile(double width, String label, String value, IconData icon, Color color) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppDecor.card(depthColor: AppColors.border),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color),
            ),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.textMid,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated bars: the tutor "speaking" indicator and the waveform shown
/// while the learner is talking (height follows the microphone level).
class _Waveform extends StatelessWidget {
  final Animation<double> animation;
  final ValueListenable<double>? level;
  final bool active;
  final int bars;
  final double maxHeight;
  final Color color;

  const _Waveform({
    required this.animation,
    required this.active,
    required this.bars,
    required this.maxHeight,
    required this.color,
    this.level,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable?>[animation, level]),
      builder: (BuildContext context, Widget? child) {
        final double phase = animation.value * 2 * math.pi;
        final double lvl = level?.value ?? 0.5;
        return SizedBox(
          height: maxHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List<Widget>.generate(bars, (int i) {
              final double wave = (math.sin(phase + i * 0.6) + 1) / 2;
              final double h = active ? 4 + wave * (maxHeight - 4) * (0.3 + 0.7 * lvl) : 4;
              return Container(
                width: 4,
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: active ? color : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
