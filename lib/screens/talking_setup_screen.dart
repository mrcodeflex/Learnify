import 'package:flutter/material.dart';

import '../data/languages_data.dart';
import '../data/talking_scenarios.dart';
import '../models/language_model.dart';
import '../models/talking_model.dart';
import '../theme/app_theme.dart';
import '../widgets/duo_button.dart';
import 'live_talking_screen.dart';

/// Live Talking setup: pick language, scenario and difficulty, then start a
/// scripted conversation or a Free Talk session.
class TalkingSetupScreen extends StatefulWidget {
  /// Pre-selected language (when opened from a language page).
  final String? initialLanguageId;

  const TalkingSetupScreen({super.key, this.initialLanguageId});

  @override
  State<TalkingSetupScreen> createState() => _TalkingSetupScreenState();
}

class _TalkingSetupScreenState extends State<TalkingSetupScreen> {
  late String _languageId;
  TalkingScenario? _scenario;
  Difficulty _difficulty = Difficulty.beginner;

  @override
  void initState() {
    super.initState();
    _languageId = widget.initialLanguageId ?? 'en';
    _scenario = TalkingScenarios.all.first;
  }

  Language get _language => LanguagesData.byId(_languageId);

  void _start({required bool freeTalk}) {
    final TalkingScenario? scenario = freeTalk ? null : _scenario;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LiveTalkingScreen(
          language: _language,
          scenario: scenario,
          difficulty: _difficulty,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: <Widget>[
        const Text(
          'Live Talking',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.green),
        ),
        const SizedBox(height: 4),
        const Text(
          'Talk with your AI tutor. Speak out loud and get instant pronunciation feedback.',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textMid),
        ),
        const SizedBox(height: 20),
        _sectionTitle('1 · Language'),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: LanguagesData.all.length,
            separatorBuilder: (BuildContext context, int index) => const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int i) => _languageChip(LanguagesData.all[i]),
          ),
        ),
        const SizedBox(height: 20),
        _sectionTitle('2 · Scenario'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: TalkingScenarios.all.map(_scenarioCard).toList(),
        ),
        const SizedBox(height: 20),
        _sectionTitle('3 · Difficulty'),
        ...Difficulty.values.map(_difficultyTile),
        const SizedBox(height: 22),
        DuoButton(
          label: 'START CONVERSATION',
          icon: Icons.mic_rounded,
          onPressed: _scenario == null ? null : () => _start(freeTalk: false),
        ),
        const SizedBox(height: 12),
        DuoButton.outlined(
          label: 'FREE TALK',
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: () => _start(freeTalk: true),
        ),
        const SizedBox(height: 14),
        const Text(
          'Speech recognition runs on your phone. For languages without an offline voice pack, Android may need internet once to download it.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.textLight, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
    );
  }

  Widget _languageChip(Language language) {
    final bool selected = language.id == _languageId;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => setState(() => _languageId = language.id),
      child: Container(
        width: 86,
        padding: const EdgeInsets.all(8),
        decoration: AppDecor.card(
          radius: 18,
          color: selected ? AppColors.blueLight : Colors.white,
          borderColor: selected ? AppColors.blue : AppColors.border,
          depthColor: selected ? AppColors.blueDark : AppColors.border,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(language.flag, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: 4),
            Text(
              language.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: selected ? AppColors.blueDark : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scenarioCard(TalkingScenario scenario) {
    final bool selected = scenario.id == _scenario?.id;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => setState(() => _scenario = scenario),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppDecor.card(
          radius: 18,
          color: selected ? AppColors.greenLight : Colors.white,
          borderColor: selected ? AppColors.green : AppColors.border,
          depthColor: selected ? AppColors.greenDark : AppColors.border,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(scenario.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 4),
            Text(
              scenario.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
            ),
            Text(
              scenario.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMid,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _difficultyTile(Difficulty difficulty) {
    final bool selected = difficulty == _difficulty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _difficulty = difficulty),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: AppDecor.card(
            radius: 16,
            color: selected ? AppColors.blueLight : Colors.white,
            borderColor: selected ? AppColors.blue : AppColors.border,
            depthColor: selected ? AppColors.blueDark : AppColors.border,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? AppColors.blue : AppColors.textLight,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${difficulty.label} · ${difficulty.cefr}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      '${difficulty.description} · ${difficulty.turnCount} sentences',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMid,
                      ),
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
