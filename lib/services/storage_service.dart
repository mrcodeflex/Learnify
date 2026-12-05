import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/curriculum_data.dart';
import '../models/lesson_model.dart';

/// Offline progress store (XP, hearts, streak, completed lessons, weekly XP).
///
/// Everything lives in shared_preferences - no account, no backend.
/// Screens listen to this ChangeNotifier and rebuild when progress changes.
class StorageService extends ChangeNotifier {
  StorageService._();

  static final StorageService instance = StorageService._();

  static const int maxHearts = 5;
  static const int dailyGoalXp = 50;
  static const int xpPerCorrect = 10;

  static const String _kXp = 'xp';
  static const String _kHearts = 'hearts';
  static const String _kStreak = 'streak';
  static const String _kLastActive = 'lastActive';
  static const String _kCompleted = 'completedLessons';
  static const String _kXpByDay = 'xpByDay';

  SharedPreferences? _prefs;

  int _xp = 0;
  int _hearts = maxHearts;
  int _streak = 0;
  String _lastActive = '';
  final Set<String> _completed = <String>{};
  final Map<String, int> _xpByDay = <String, int>{};

  // ----------------------------------------------------------------- getters

  int get xp => _xp;
  int get hearts => _hearts;
  int get streak => _streak;

  /// Level = XP / 100 (never lower than 1).
  int get level => math.max(1, _xp ~/ 100);

  int get xpToday => _xpByDay[_dayKey(DateTime.now())] ?? 0;

  double get dailyGoalProgress => (xpToday / dailyGoalXp).clamp(0.0, 1.0).toDouble();

  int get totalLessonsCompleted => _completed.length;

  // -------------------------------------------------------------------- init

  /// Loads saved progress and refreshes the streak for today.
  Future<void> init() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    _prefs = p;

    _xp = p.getInt(_kXp) ?? 0;
    _hearts = (p.getInt(_kHearts) ?? maxHearts).clamp(0, maxHearts).toInt();
    _streak = p.getInt(_kStreak) ?? 0;
    _lastActive = p.getString(_kLastActive) ?? '';

    _completed
      ..clear()
      ..addAll(p.getStringList(_kCompleted) ?? const <String>[]);

    _xpByDay.clear();
    final String? raw = p.getString(_kXpByDay);
    if (raw != null) {
      try {
        final Map<String, dynamic> decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((String k, dynamic v) => _xpByDay[k] = (v as num).toInt());
      } catch (_) {
        // Corrupt data: start with an empty history.
      }
    }

    _refreshStreak();
    notifyListeners();
  }

  // ------------------------------------------------------------- date helpers

  static String _dayKey(DateTime d) {
    final String m = d.month.toString().padLeft(2, '0');
    final String day = d.day.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-$m-$day';
  }

  static DateTime? _parseDay(String s) {
    final List<String> p = s.split('-');
    if (p.length != 3) return null;
    final int? y = int.tryParse(p[0]);
    final int? m = int.tryParse(p[1]);
    final int? d = int.tryParse(p[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }

  static DateTime _todayUtc() {
    final DateTime n = DateTime.now();
    return DateTime.utc(n.year, n.month, n.day);
  }

  /// Breaks the streak if the learner skipped a whole day.
  void _refreshStreak() {
    final DateTime? last = _parseDay(_lastActive);
    if (last == null) {
      _streak = 0;
      return;
    }
    if (_todayUtc().difference(last).inDays > 1 && _streak != 0) {
      _streak = 0;
      _persist();
    }
  }

  /// Called whenever XP is earned: extends or restarts the streak.
  void _markActiveToday() {
    final String today = _dayKey(DateTime.now());
    if (_lastActive == today) return;
    final DateTime? last = _parseDay(_lastActive);
    if (last != null && _todayUtc().difference(last).inDays == 1) {
      _streak += 1;
    } else {
      _streak = 1;
    }
    _lastActive = today;
  }

  // ------------------------------------------------------------------- write

  Future<void> _persist() async {
    final SharedPreferences? p = _prefs;
    if (p == null) return;
    await p.setInt(_kXp, _xp);
    await p.setInt(_kHearts, _hearts);
    await p.setInt(_kStreak, _streak);
    await p.setString(_kLastActive, _lastActive);
    await p.setStringList(_kCompleted, _completed.toList());
    await p.setString(_kXpByDay, jsonEncode(_xpByDay));
  }

  /// Adds XP (also counts for today's goal, the weekly chart and the streak).
  void addXp(int amount) {
    if (amount <= 0) return;
    _xp += amount;
    final String key = _dayKey(DateTime.now());
    _xpByDay[key] = (_xpByDay[key] ?? 0) + amount;
    _markActiveToday();
    _persist();
    notifyListeners();
  }

  void loseHeart() {
    if (_hearts > 0) _hearts -= 1;
    _persist();
    notifyListeners();
  }

  void refillHearts() {
    _hearts = maxHearts;
    _persist();
    notifyListeners();
  }

  void completeLesson(String languageId, int skillNumber, int lessonNumber) {
    _completed.add(Lesson.makeId(languageId, skillNumber, lessonNumber));
    _persist();
    notifyListeners();
  }

  /// Deletes all progress (Profile -> Reset Progress).
  Future<void> resetProgress() async {
    _xp = 0;
    _hearts = maxHearts;
    _streak = 0;
    _lastActive = '';
    _completed.clear();
    _xpByDay.clear();
    await _persist();
    notifyListeners();
  }

  // ------------------------------------------------------------ skill tree

  bool isLessonCompleted(String languageId, int skillNumber, int lessonNumber) =>
      _completed.contains(Lesson.makeId(languageId, skillNumber, lessonNumber));

  int completedLessonsInSkill(String languageId, int skillNumber) {
    int count = 0;
    for (int l = 1; l <= Skill.lessonsPerSkill; l++) {
      if (isLessonCompleted(languageId, skillNumber, l)) count++;
    }
    return count;
  }

  bool isSkillCompleted(String languageId, int skillNumber) =>
      completedLessonsInSkill(languageId, skillNumber) >= Skill.lessonsPerSkill;

  /// Skill 1 is always open. Every other skill needs the previous one to be
  /// finished - which also means Unit N+1 needs Unit N to be finished.
  bool isSkillUnlocked(String languageId, int skillNumber) =>
      skillNumber <= 1 || isSkillCompleted(languageId, skillNumber - 1);

  /// Lessons inside a skill unlock one after the other.
  bool isLessonUnlocked(String languageId, int skillNumber, int lessonNumber) {
    if (!isSkillUnlocked(languageId, skillNumber)) return false;
    return lessonNumber <= 1 || isLessonCompleted(languageId, skillNumber, lessonNumber - 1);
  }

  /// The first skill that is not finished yet (the pulsing green node).
  int currentSkillNumber(String languageId) {
    for (int s = 1; s <= CurriculumData.skillCount; s++) {
      if (!isSkillCompleted(languageId, s)) return s;
    }
    return CurriculumData.skillCount;
  }

  int completedSkills(String languageId) {
    int count = 0;
    for (int s = 1; s <= CurriculumData.skillCount; s++) {
      if (isSkillCompleted(languageId, s)) count++;
    }
    return count;
  }

  int lessonsCompletedFor(String languageId) =>
      _completed.where((String id) => id.startsWith('$languageId:')).length;

  /// 0..1 progress through the 200 lessons of a language.
  double languageProgress(String languageId) =>
      (lessonsCompletedFor(languageId) / CurriculumData.lessonsPerLanguage)
          .clamp(0.0, 1.0)
          .toDouble();

  /// 0..1 progress through the 20 lessons of a unit.
  double unitProgress(String languageId, int unitNumber) {
    final int firstSkill = (unitNumber - 1) * 2 + 1;
    int done = 0;
    for (int s = firstSkill; s < firstSkill + 2; s++) {
      done += completedLessonsInSkill(languageId, s);
    }
    return done / (2 * Skill.lessonsPerSkill);
  }

  // ---------------------------------------------------------------- weekly XP

  /// XP earned on each day of the current week, Monday first.
  List<int> weeklyXp() {
    final DateTime now = DateTime.now();
    final DateTime monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    return List<int>.generate(7, (int i) {
      final DateTime d = DateTime(monday.year, monday.month, monday.day + i);
      return _xpByDay[_dayKey(d)] ?? 0;
    });
  }
}
