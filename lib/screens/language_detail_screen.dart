import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import '../models/language_model.dart';
import '../models/lesson_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/heart_widget.dart';
import '../widgets/progress_bar.dart';
import 'alphabet_screen.dart';
import 'lesson_screen.dart';
import 'talking_setup_screen.dart';

/// Duolingo-style learning path: unit banners and a winding zig-zag of
/// skill nodes. Locked = grey, current = pulsing green, done = gold crown.
class LanguageDetailScreen extends StatelessWidget {
  final Language language;

  const LanguageDetailScreen({super.key, required this.language});

  @override
  Widget build(BuildContext context) {
    final StorageService store = StorageService.instance;
    return Scaffold(
      appBar: AppBar(
        title: Text('${language.flag} ${language.name}'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Alphabet (Level 0)',
            icon: const Icon(Icons.sort_by_alpha_rounded, color: AppColors.blue),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => AlphabetScreen(language: language)),
            ),
          ),
          IconButton(
            tooltip: 'Live Talking',
            icon: const Icon(Icons.mic_rounded, color: AppColors.green),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('Live Talking')),
                  body: TalkingSetupScreen(initialLanguageId: language.id),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          final int current = store.currentSkillNumber(language.id);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: <Widget>[
              _levelZeroCard(context),
              const SizedBox(height: 8),
              for (final Unit unit in CurriculumData.units) ...<Widget>[
                _UnitBanner(unit: unit, language: language, store: store),
                for (final Skill skill in unit.skills)
                  _SkillRow(
                    skill: skill,
                    language: language,
                    store: store,
                    isCurrent: skill.number == current && store.isSkillUnlocked(language.id, skill.number),
                    onTap: () => _onSkillTap(context, store, skill),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _levelZeroCard(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => AlphabetScreen(language: language)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppDecor.card(
          color: AppColors.blueLight,
          borderColor: AppColors.blue,
          depthColor: AppColors.blueDark,
        ),
        child: Row(
          children: <Widget>[
            const Text('🔤', style: TextStyle(fontSize: 34)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'Level 0 · Alphabet',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    '${language.letterCount} characters · ${language.scriptName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMid,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.blue, size: 30),
          ],
        ),
      ),
    );
  }

  void _onSkillTap(BuildContext context, StorageService store, Skill skill) {
    if (!store.isSkillUnlocked(language.id, skill.number)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(
            skill.isFirstOfUnit
                ? 'Finish Unit ${skill.unitNumber - 1} to unlock this unit.'
                : 'Finish the previous skill first.',
          ),
        ));
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext sheetContext) => _LessonSheet(language: language, skill: skill),
    );
  }
}

// ---------------------------------------------------------------------------
// Unit banner
// ---------------------------------------------------------------------------

class _UnitBanner extends StatelessWidget {
  final Unit unit;
  final Language language;
  final StorageService store;

  const _UnitBanner({required this.unit, required this.language, required this.store});

  @override
  Widget build(BuildContext context) {
    final double progress = store.unitProgress(language.id, unit.number);
    final int percent = (progress * 100).round();
    return Container(
      margin: const EdgeInsets.only(top: 20, bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unit.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[BoxShadow(color: unit.shadowColor, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'UNIT ${unit.number} · ${unit.cefrLevel}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            unit.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          DuoProgressBar(
            value: progress,
            height: 12,
            color: Colors.white,
            backgroundColor: Colors.white.withOpacity(0.3),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// One skill node on the winding path
// ---------------------------------------------------------------------------

class _SkillRow extends StatelessWidget {
  final Skill skill;
  final Language language;
  final StorageService store;
  final bool isCurrent;
  final VoidCallback onTap;

  const _SkillRow({
    required this.skill,
    required this.language,
    required this.store,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool completed = store.isSkillCompleted(language.id, skill.number);
    final bool unlocked = store.isSkillUnlocked(language.id, skill.number);
    final int done = store.completedLessonsInSkill(language.id, skill.number);

    // Sine wave gives the typical winding path: 0, +64, 0, -64, 0, ...
    final double dx = math.sin((skill.number - 1) * math.pi / 2) * 64;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: Transform.translate(
          offset: Offset(dx, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _SkillNode(
                skill: skill,
                completed: completed,
                unlocked: unlocked,
                isCurrent: isCurrent,
                progress: done / Skill.lessonsPerSkill,
                onTap: onTap,
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 150,
                child: Text(
                  skill.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    color: unlocked ? AppColors.textDark : AppColors.textLight,
                  ),
                ),
              ),
              if (unlocked)
                Text(
                  '$done / ${Skill.lessonsPerSkill} lessons',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppColors.textMid,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillNode extends StatefulWidget {
  final Skill skill;
  final bool completed;
  final bool unlocked;
  final bool isCurrent;
  final double progress;
  final VoidCallback onTap;

  const _SkillNode({
    required this.skill,
    required this.completed,
    required this.unlocked,
    required this.isCurrent,
    required this.progress,
    required this.onTap,
  });

  @override
  State<_SkillNode> createState() => _SkillNodeState();
}

class _SkillNodeState extends State<_SkillNode> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    if (widget.isCurrent) _pulse.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _SkillNode oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isCurrent && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.isCurrent && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color face;
    final Color depth;
    final Widget icon;
    if (widget.completed) {
      face = AppColors.gold;
      depth = AppColors.goldDark;
      icon = const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 40);
    } else if (!widget.unlocked) {
      face = AppColors.lockedGrey;
      depth = AppColors.lockedGreyDark;
      icon = const Icon(Icons.lock_rounded, color: AppColors.lockedGreyDark, size: 34);
    } else {
      face = AppColors.green;
      depth = AppColors.greenDark;
      icon = Text(widget.skill.icon, style: const TextStyle(fontSize: 34));
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (BuildContext context, Widget? child) {
          final double glow = widget.isCurrent ? _pulse.value : 0;
          return SizedBox(
            width: 104,
            height: 104,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (widget.isCurrent)
                  Container(
                    width: 88 + glow * 16,
                    height: 88 + glow * 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.green.withOpacity(0.28 * (1 - glow)),
                    ),
                  ),
                if (widget.unlocked && !widget.completed)
                  SizedBox(
                    width: 94,
                    height: 94,
                    child: CircularProgressIndicator(
                      value: widget.progress,
                      strokeWidth: 6,
                      color: AppColors.gold,
                      backgroundColor: AppColors.border,
                    ),
                  ),
                Container(
                  width: 78,
                  height: 78,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: face,
                    boxShadow: <BoxShadow>[BoxShadow(color: depth, offset: const Offset(0, 6))],
                  ),
                  child: icon,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet: the 10 lessons of a skill
// ---------------------------------------------------------------------------

class _LessonSheet extends StatelessWidget {
  final Language language;
  final Skill skill;

  const _LessonSheet({required this.language, required this.skill});

  @override
  Widget build(BuildContext context) {
    final StorageService store = StorageService.instance;
    final NavigatorState navigator = Navigator.of(context);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.82),
        child: ListenableBuilder(
          listenable: store,
          builder: (BuildContext context, Widget? child) {
            final int done = store.completedLessonsInSkill(language.id, skill.number);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: <Widget>[
                      Text(skill.icon, style: const TextStyle(fontSize: 34)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              skill.title,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                            ),
                            Text(
                              '$done / ${Skill.lessonsPerSkill} lessons · ${Skill.questionsPerLesson} questions each',
                              style: const TextStyle(
                                color: AppColors.textMid,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      HeartWidget(hearts: store.hearts),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: Skill.lessonsPerSkill,
                    itemBuilder: (BuildContext context, int i) {
                      final int number = i + 1;
                      final bool completed =
                          store.isLessonCompleted(language.id, skill.number, number);
                      final bool unlocked =
                          store.isLessonUnlocked(language.id, skill.number, number);
                      return _LessonTile(
                        number: number,
                        completed: completed,
                        unlocked: unlocked,
                        onTap: () {
                          if (!unlocked) return;
                          navigator.pop();
                          navigator.push(
                            MaterialPageRoute<void>(
                              builder: (_) => LessonScreen(
                                language: language,
                                skillNumber: skill.number,
                                lessonNumber: number,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final int number;
  final bool completed;
  final bool unlocked;
  final VoidCallback onTap;

  const _LessonTile({
    required this.number,
    required this.completed,
    required this.unlocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = completed
        ? AppColors.gold
        : unlocked
            ? AppColors.green
            : AppColors.lockedGreyDark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: AppDecor.card(
            radius: 16,
            color: unlocked ? Colors.white : AppColors.surface,
            borderColor: unlocked ? color : AppColors.border,
            depthColor: unlocked ? color : null,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: completed
                    ? const Icon(Icons.check_rounded, color: Colors.white)
                    : unlocked
                        ? Text(
                            '$number',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 17,
                            ),
                          )
                        : const Icon(Icons.lock_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Lesson $number',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: unlocked ? AppColors.textDark : AppColors.textLight,
                  ),
                ),
              ),
              Text(
                completed
                    ? 'PRACTICE'
                    : unlocked
                        ? 'START'
                        : '',
                style: TextStyle(color: color, fontWeight: FontWeight.w900, letterSpacing: 0.8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
