import 'package:flutter/material.dart';

import '../data/languages_data.dart';
import '../models/language_model.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/heart_widget.dart';
import '../widgets/progress_bar.dart';
import 'language_detail_screen.dart';

/// Home: top bar (XP, hearts, streak), language search, daily goal and the
/// grid of all 12 languages with their progress.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Language language) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LanguageDetailScreen(language: language)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final StorageService store = StorageService.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<Language> languages =
            LanguagesData.all.where((Language l) => l.matchesQuery(_query)).toList();

        return CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(child: _topBar(store)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Learn 12 Languages Without Login',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMid,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _search,
                      onChanged: (String v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: 'Search languages',
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _search.clear();
                                  setState(() => _query = '');
                                },
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _dailyGoal(store),
                    const SizedBox(height: 18),
                    const Text(
                      'Choose a language',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
            if (languages.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No languages found',
                      style: TextStyle(
                        color: AppColors.textLight,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 176,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) =>
                        _languageCard(languages[index], store),
                    childCount: languages.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _topBar(StorageService store) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: <Widget>[
          const Text(
            'Learnify',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.green,
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          StatChip(icon: Icons.bolt_rounded, color: AppColors.gold, label: '${store.xp}'),
          const SizedBox(width: 12),
          HeartWidget(hearts: store.hearts),
          const SizedBox(width: 12),
          StatChip(
            icon: Icons.local_fire_department_rounded,
            color: AppColors.orange,
            label: '${store.streak}',
          ),
        ],
      ),
    );
  }

  Widget _dailyGoal(StorageService store) {
    final int done = store.xpToday;
    final bool reached = done >= StorageService.dailyGoalXp;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppDecor.card(
        color: reached ? AppColors.greenLight : Colors.white,
        borderColor: reached ? AppColors.green : AppColors.border,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                reached ? Icons.check_circle_rounded : Icons.flag_rounded,
                color: reached ? AppColors.green : AppColors.blue,
              ),
              const SizedBox(width: 8),
              const Text(
                'Daily Goal',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const Spacer(),
              Text(
                '${done > StorageService.dailyGoalXp ? StorageService.dailyGoalXp : done} / ${StorageService.dailyGoalXp} XP',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMid,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DuoProgressBar(
            value: store.dailyGoalProgress,
            color: reached ? AppColors.green : AppColors.blue,
          ),
        ],
      ),
    );
  }

  Widget _languageCard(Language language, StorageService store) {
    final double progress = store.languageProgress(language.id);
    final int percent = (progress * 100).round();
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _open(language),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppDecor.card(depthColor: AppColors.border),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(language.flag, style: const TextStyle(fontSize: 42)),
            const Spacer(),
            Text(
              language.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            Text(
              language.scriptName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMid,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: DuoProgressBar(value: progress, height: 10, color: language.color),
                ),
                const SizedBox(width: 8),
                Text(
                  '$percent%',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
