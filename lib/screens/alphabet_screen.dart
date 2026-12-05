import 'package:flutter/material.dart';

import '../models/language_model.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';

/// Level 0: the whole alphabet. Tap a letter to hear it (flutter_tts at
/// speed 0.5) and see the big letter, its sound and an example word.
class AlphabetScreen extends StatefulWidget {
  final Language language;

  const AlphabetScreen({super.key, required this.language});

  @override
  State<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends State<AlphabetScreen> {
  AlphabetLetter? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.language.alphabet.isNotEmpty) _selected = widget.language.alphabet.first;
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  void _select(AlphabetLetter letter) {
    setState(() => _selected = letter);
    TtsService.instance.speak(letter.letter, widget.language.ttsLocale, rate: 0.5);
  }

  void _speakExample(AlphabetLetter letter) {
    TtsService.instance.speak(letter.exampleWord, widget.language.ttsLocale, rate: 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final Language language = widget.language;
    final AlphabetLetter? selected = _selected;

    return Scaffold(
      appBar: AppBar(title: Text('${language.flag} Alphabet · Level 0')),
      body: Column(
        children: <Widget>[
          if (selected != null) _detailCard(language, selected),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${language.letterCount} characters · tap to listen',
                style: const TextStyle(
                  color: AppColors.textMid,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemCount: language.alphabet.length,
              itemBuilder: (BuildContext context, int index) {
                final AlphabetLetter letter = language.alphabet[index];
                final bool isSelected = identical(letter, selected);
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _select(letter),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: AppDecor.card(
                      radius: 16,
                      color: isSelected ? AppColors.blueLight : Colors.white,
                      borderColor: isSelected ? AppColors.blue : AppColors.border,
                      depthColor: isSelected ? AppColors.blueDark : AppColors.border,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          letter.letter,
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: isSelected ? AppColors.blueDark : AppColors.textDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailCard(Language language, AlphabetLetter letter) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: AppDecor.card(
        color: AppColors.blueLight,
        borderColor: AppColors.blue,
        depthColor: AppColors.blueDark,
        radius: 24,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 112,
            height: 112,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  letter.letter,
                  style: const TextStyle(fontSize: 68, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Sounds like',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blueDark.withOpacity(0.8),
                  ),
                ),
                Text(
                  letter.pronunciation,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Directionality(
                  textDirection: language.textDirection,
                  child: Text(
                    letter.exampleWord,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  letter.exampleMeaning,
                  style: const TextStyle(
                    color: AppColors.textMid,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    _speakButton(Icons.volume_up_rounded, 'Letter', () => _select(letter)),
                    const SizedBox(width: 8),
                    _speakButton(Icons.record_voice_over_rounded, 'Word', () => _speakExample(letter)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _speakButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.blue,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
