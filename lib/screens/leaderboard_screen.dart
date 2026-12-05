import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';

/// One row of the (fake, offline) leaderboard.
class _Entry {
  final String name;
  final String avatar;
  final int xp;
  final bool isYou;

  const _Entry(this.name, this.avatar, this.xp, {this.isYou = false});
}

/// Fake leaderboard: 9 made-up learners plus you = 10 users, ranked by XP.
/// Everything is local - nobody else's data is ever sent or received.
class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  static const List<_Entry> _others = <_Entry>[
    _Entry('Aarav', '🦊', 3200),
    _Entry('Sofia', '🦄', 2780),
    _Entry('Liam', '🐼', 2450),
    _Entry('Mei', '🐱', 2100),
    _Entry('Hana', '🐰', 1750),
    _Entry('Omar', '🦁', 1400),
    _Entry('Priya', '🦋', 980),
    _Entry('Lucas', '🐸', 640),
    _Entry('Fatima', '🐢', 310),
  ];

  @override
  Widget build(BuildContext context) {
    final StorageService store = StorageService.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final List<_Entry> entries = <_Entry>[
          ..._others,
          _Entry('You', '🙂', store.xp, isYou: true),
        ]..sort((_Entry a, _Entry b) {
            final int byXp = b.xp.compareTo(a.xp);
            if (byXp != 0) return byXp;
            // On equal XP the learner is shown above the made-up users.
            return a.isYou ? -1 : (b.isYou ? 1 : 0);
          });
        final int myRank = entries.indexWhere((_Entry e) => e.isYou) + 1;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: <Widget>[
            const Text(
              'Leaderboard',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: AppColors.gold),
            ),
            const SizedBox(height: 4),
            Text(
              'You are #$myRank of ${entries.length} this week',
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textMid),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < entries.length; i++) _row(i + 1, entries[i]),
          ],
        );
      },
    );
  }

  Widget _row(int rank, _Entry e) {
    final String medal = rank == 1 ? '🥇' : rank == 2 ? '🥈' : rank == 3 ? '🥉' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: AppDecor.card(
          radius: 18,
          color: e.isYou ? AppColors.greenLight : Colors.white,
          borderColor: e.isYou ? AppColors.green : AppColors.border,
          depthColor: e.isYou ? AppColors.greenDark : AppColors.border,
        ),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 40,
              child: medal.isNotEmpty
                  ? Text(medal, style: const TextStyle(fontSize: 26))
                  : Text(
                      '$rank',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textMid,
                      ),
                    ),
            ),
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: e.isYou ? Colors.white : AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: Text(e.avatar, style: const TextStyle(fontSize: 26)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                e.name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: e.isYou ? AppColors.greenDark : AppColors.textDark,
                ),
              ),
            ),
            Text(
              '${e.xp} XP',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
