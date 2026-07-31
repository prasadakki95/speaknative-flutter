import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/language/languages.dart';
import '../../core/supabase/supabase_init.dart';
import '../models/models.dart';

class DailyRepository {
  Future<List<DailyModule>> fetchModules(String targetLangCode) async {
    final langFullId = codeToFullId(targetLangCode);
    try {
      final data = await supabase
          .from('daily_modules')
          .select('*, phrases(count)')
          .eq('language_id', langFullId)
          .eq('is_published', true)
          .order('day_number');
      return (data as List)
          .map((e) => DailyModule.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Phrase>> fetchPhrases(String moduleId) async {
    try {
      final data = await supabase
          .from('phrases')
          .select()
          .eq('daily_module_id', moduleId)
          .order('sequence_order');
      return (data as List)
          .map((e) => Phrase.fromDailyJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<DailyChallenge?> fetchTodayChallenge(String targetLangCode) async {
    final langFullId = codeToFullId(targetLangCode);
    final today = DateTime.now().toIso8601String().split('T').first;
    try {
      final data = await supabase
          .from('daily_challenges')
          .select()
          .eq('language_id', langFullId)
          .eq('challenge_date', today)
          .maybeSingle();
      if (data == null) return null;
      return DailyChallenge.fromJson(Map<String, dynamic>.from(data));
    } catch (_) {
      return null;
    }
  }
}

class DailyProgressNotifier extends StateNotifier<({Set<String> days, Set<String> challenges})> {
  DailyProgressNotifier(this.userId)
      : super((days: <String>{}, challenges: <String>{})) {
    if (userId != null) _load();
  }

  final String? userId;

  Future<void> _load() async {
    if (userId == null) return;
    try {
      final dayRes = await supabase
          .from('user_day_progress')
          .select('daily_module_id')
          .eq('user_id', userId!)
          .eq('is_completed', true);
      final challengeRes = await supabase
          .from('user_challenge_progress')
          .select('challenge_id')
          .eq('user_id', userId!)
          .eq('is_completed', true);
      state = (
        days: (dayRes as List)
            .map((e) => e['daily_module_id'] as String)
            .toSet(),
        challenges: (challengeRes as List)
            .map((e) => e['challenge_id'] as String)
            .toSet(),
      );
    } catch (_) {}
  }

  bool isDayCompleted(String moduleId) => state.days.contains(moduleId);

  bool isChallengeCompleted(String challengeId) =>
      state.challenges.contains(challengeId);

  int highestCompletedDay(List<DailyModule> modules) {
    var highest = 0;
    for (final m in modules) {
      if (state.days.contains(m.id) && m.dayNumber > highest) {
        highest = m.dayNumber;
      }
    }
    return highest;
  }

  Future<void> completeDay(String moduleId) async {
    if (userId == null || state.days.contains(moduleId)) return;
    await supabase.from('user_day_progress').upsert({
      'user_id': userId,
      'daily_module_id': moduleId,
      'is_completed': true,
      'completed_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,daily_module_id');
    state = (days: {...state.days, moduleId}, challenges: state.challenges);
  }

  Future<void> completeChallenge(String challengeId) async {
    if (userId == null || state.challenges.contains(challengeId)) return;
    await supabase.from('user_challenge_progress').upsert({
      'user_id': userId,
      'challenge_id': challengeId,
      'is_completed': true,
      'completed_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,challenge_id');
    state = (
      days: state.days,
      challenges: {...state.challenges, challengeId},
    );
  }
}

final dailyRepositoryProvider = Provider((ref) => DailyRepository());

final dailyProgressProvider = StateNotifierProvider.family<
    DailyProgressNotifier,
    ({Set<String> days, Set<String> challenges}),
    String?>((ref, userId) {
  return DailyProgressNotifier(userId);
});
