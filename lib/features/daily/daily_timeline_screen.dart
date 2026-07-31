import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../data/local/language_store.dart';
import '../../data/local/progress_store.dart';
import '../../data/models/models.dart';
import '../../data/repositories/daily_repository.dart';
import '../auth/auth_provider.dart';
import 'daily_challenge_card.dart';

class DailyTimelineScreen extends ConsumerWidget {
  const DailyTimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) {
      return Center(
        child: FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('Sign in for Daily Lessons'),
        ),
      );
    }

    final target = ref.watch(languageProvider).targetLanguage;
    final progress = ref.watch(progressProvider);
    final userId = session.user.id;
    final dayProgress = ref.watch(dailyProgressProvider(userId));

    return FutureBuilder<List<DailyModule>>(
      future: ref.read(dailyRepositoryProvider).fetchModules(target),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final modules = snap.data ?? [];
        final highest = ref.read(dailyProgressProvider(userId).notifier).highestCompletedDay(modules);
        final completedCount = modules.where((m) => dayProgress.days.contains(m.id)).length;
        final pct = modules.isEmpty ? 0.0 : completedCount / modules.length;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Daily Lessons',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text('Learn something new every day.', style: TextStyle(color: AppColors.slate500)),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: pct, borderRadius: BorderRadius.circular(8), minHeight: 8),
            const SizedBox(height: 8),
            Text('${(pct * 100).round()}% · Streak ${progress.streak} days',
                style: const TextStyle(color: AppColors.slate500, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            DailyChallengeCard(userId: userId, onTap: () {}),
            const SizedBox(height: 20),
            if (modules.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Column(
                  children: [
                    Icon(Icons.calendar_today, size: 48, color: AppColors.slate300),
                    SizedBox(height: 12),
                    Text('No daily lessons yet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
                    SizedBox(height: 6),
                    Text('Daily lessons for this language are coming soon!',
                        textAlign: TextAlign.center, style: TextStyle(color: AppColors.slate400)),
                  ],
                ),
              )
            else
              ...modules.map((mod) {
                final completed = dayProgress.days.contains(mod.id);
                final locked = mod.dayNumber > highest + 1;
                final current = mod.dayNumber == highest + 1;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: locked
                      ? AppColors.slate50
                      : completed
                          ? const Color(0xFFECFDF5)
                          : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: current
                          ? AppColors.indigo
                          : completed
                              ? const Color(0xFFA7F3D0)
                              : AppColors.slate200,
                      width: current ? 2 : 1,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: locked
                          ? AppColors.slate200
                          : completed
                              ? AppColors.emerald
                              : current
                                  ? AppColors.indigo
                                  : AppColors.slate100,
                      foregroundColor: locked ? AppColors.slate400 : Colors.white,
                      child: Text('${mod.dayNumber}', style: const TextStyle(fontWeight: FontWeight.w900)),
                    ),
                    title: Text('${mod.icon} ${mod.title}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: locked ? AppColors.slate400 : AppColors.slate900,
                        )),
                    subtitle: Text('${mod.phraseCount} phrases',
                        style: TextStyle(color: locked ? AppColors.slate300 : AppColors.slate500)),
                    trailing: Icon(
                      locked
                          ? Icons.lock
                          : completed
                              ? Icons.check_circle
                              : Icons.arrow_forward,
                      color: locked
                          ? AppColors.slate400
                          : completed
                              ? AppColors.emerald
                              : AppColors.indigo,
                    ),
                    onTap: locked
                        ? null
                        : () => context.push('/daily-lesson/${mod.id}', extra: mod),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}
