import 'package:flutter/material.dart';

import '../data/languages_data.dart';
import '../models/language_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/duo_button.dart';
import '../widgets/progress_bar.dart';

/// Profile: stats, weekly XP chart, progress per language and reset.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final StorageService store = StorageService.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: <Widget>[
            _header(store),
            const SizedBox(height: 18),
            _statsGrid(context, store),
            const SizedBox(height: 22),
            const Text('Weekly XP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            _weeklyChart(store),
            const SizedBox(height: 22),
            const Text('Progress per language',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            for (final Language language in LanguagesData.all) _languageRow(language, store),
            const SizedBox(height: 22),
            DuoButton(
              label: 'RESET PROGRESS',
              icon: Icons.restart_alt_rounded,
              color: AppColors.red,
              depthColor: AppColors.redDark,
              onPressed: () => _confirmReset(context, store),
            ),
          ],
        );
      },
    );
  }

  Widget _header(StorageService store) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppDecor.card(
        radius: 24,
        color: AppColors.greenLight,
        borderColor: AppColors.green,
        depthColor: AppColors.greenDark,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 70,
            height: 70,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Text('🙂', style: TextStyle(fontSize: 40)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('You', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                Text(
                  'Level ${store.level} · ${store.xp} XP',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.greenDark,
                  ),
                ),
                const SizedBox(height: 8),
                DuoProgressBar(
                  value: (store.xp % 100) / 100,
                  height: 12,
                  backgroundColor: Colors.white,
                ),
                const SizedBox(height: 2),
                Text(
                  '${100 - (store.xp % 100)} XP to next level',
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
    );
  }

  Widget _statsGrid(BuildContext context, StorageService store) {
    final double width = (MediaQuery.of(context).size.width - 32 - 12) / 2;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: <Widget>[
        _statTile(width, 'Total XP', '${store.xp}', const Icon(Icons.bolt_rounded, color: AppColors.gold, size: 30)),
        _statTile(width, 'Level', '${store.level}', const Icon(Icons.military_tech_rounded, color: AppColors.purple, size: 30)),
        _statTile(width, 'Day streak', '${store.streak}', const Icon(Icons.local_fire_department_rounded, color: AppColors.orange, size: 30)),
        _statTile(width, 'Lessons done', '${store.totalLessonsCompleted}', const Icon(Icons.menu_book_rounded, color: AppColors.blue, size: 30)),
        _statTile(
          width,
          'Hearts',
          '${store.hearts} / ${StorageService.maxHearts}',
          const Icon(Icons.favorite_rounded, color: AppColors.red, size: 30),
        ),
      ],
    );
  }

  Widget _statTile(double width, String label, String value, Widget icon) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppDecor.card(depthColor: AppColors.border),
        child: Row(
          children: <Widget>[
            icon,
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textMid,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Seven bars, Monday to Sunday. Today is highlighted in green.
  Widget _weeklyChart(StorageService store) {
    const List<String> days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final List<int> values = store.weeklyXp();
    final int todayIndex = DateTime.now().weekday - 1;
    int maxValue = StorageService.dailyGoalXp;
    for (final int v in values) {
      if (v > maxValue) maxValue = v;
    }
    const double chartHeight = 120;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
      decoration: AppDecor.card(depthColor: AppColors.border),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List<Widget>.generate(7, (int i) {
          final int v = values[i];
          final double barHeight = v == 0 ? 6 : 8 + (v / maxValue) * (chartHeight - 8);
          final bool isToday = i == todayIndex;
          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '$v',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: v == 0 ? AppColors.textLight : AppColors.textMid,
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: chartHeight,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                      width: 22,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: v == 0
                            ? AppColors.border
                            : (isToday ? AppColors.green : AppColors.blue),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  days[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: isToday ? AppColors.green : AppColors.textMid,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _languageRow(Language language, StorageService store) {
    final double progress = store.languageProgress(language.id);
    final int lessons = store.lessonsCompletedFor(language.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppDecor.card(radius: 16),
        child: Row(
          children: <Widget>[
            Text(language.flag, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          language.name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                        ),
                      ),
                      Text(
                        '${(progress * 100).round()}%',
                        style: TextStyle(fontWeight: FontWeight.w900, color: language.color),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  DuoProgressBar(value: progress, height: 10, color: language.color),
                  const SizedBox(height: 4),
                  Text(
                    '$lessons / 200 lessons',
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
    );
  }

  Future<void> _confirmReset(BuildContext context, StorageService store) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text(
          'This deletes all XP, hearts, streak and completed lessons on this phone. It cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('RESET', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await store.resetProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Progress was reset.')));
      }
    }
  }
}
