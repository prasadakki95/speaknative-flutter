import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

const _kProgressKey = 'kannadaProgress';
const xpPerLesson = 50;

class ProgressNotifier extends StateNotifier<UserProgress> {
  ProgressNotifier() : super(const UserProgress()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kProgressKey);
    if (raw == null) return;
    try {
      state = UserProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      _maybeResetStreak();
    } catch (_) {}
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kProgressKey, jsonEncode(state.toJson()));
  }

  void _maybeResetStreak() {
    final last = state.lastCompletedDate;
    if (last == null) return;
    final lastDate = DateTime.tryParse(last);
    if (lastDate == null) return;
    final today = DateTime.now();
    final lastDay = DateTime(lastDate.year, lastDate.month, lastDate.day);
    final todayDay = DateTime(today.year, today.month, today.day);
    final yesterday = todayDay.subtract(const Duration(days: 1));
    if (lastDay != todayDay && lastDay != yesterday && state.streak != 0) {
      state = state.copyWith(streak: 0);
      _persist();
    }
  }

  ({int streak, String lastCompletedDate}) _updateStreak() {
    final today = DateTime.now();
    final last = state.lastCompletedDate != null
        ? DateTime.tryParse(state.lastCompletedDate!)
        : null;
    final lastDay = last != null
        ? DateTime(last.year, last.month, last.day)
        : null;
    final todayDay = DateTime(today.year, today.month, today.day);
    final yesterday = todayDay.subtract(const Duration(days: 1));

    int newStreak = state.streak;
    if (lastDay != todayDay) {
      if (lastDay == yesterday) {
        newStreak += 1;
      } else {
        newStreak = 1;
      }
    }
    return (streak: newStreak, lastCompletedDate: DateTime.now().toIso8601String());
  }

  Future<void> completeLesson(String lessonId) async {
    final already = state.completedLessons.contains(lessonId);
    final streakInfo = _updateStreak();
    final lessons = already
        ? state.completedLessons
        : [...state.completedLessons, lessonId];
    state = state.copyWith(
      xp: already ? state.xp : state.xp + xpPerLesson,
      completedLessons: lessons,
      streak: streakInfo.streak,
      lastCompletedDate: streakInfo.lastCompletedDate,
    );
    await _persist();
  }

  Future<void> addGameXp(int points, String gameType) async {
    final streakInfo = _updateStreak();
    state = state.copyWith(
      xp: state.xp + points,
      totalGamesPlayed: state.totalGamesPlayed + 1,
      streak: streakInfo.streak,
      lastCompletedDate: streakInfo.lastCompletedDate,
      puzzlesCompleted:
          gameType == 'puzzle' ? state.puzzlesCompleted + 1 : null,
      scramblesCompleted:
          gameType == 'scramble' ? state.scramblesCompleted + 1 : null,
      challengesCompleted:
          gameType == 'challenge' ? state.challengesCompleted + 1 : null,
    );
    await _persist();
  }

  bool isLessonCompleted(String lessonId) =>
      state.completedLessons.contains(lessonId);
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, UserProgress>((ref) {
  return ProgressNotifier();
});
