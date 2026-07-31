import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/local/progress_store.dart';
import '../../data/models/models.dart';
import '../../data/repositories/daily_repository.dart';
import '../auth/auth_provider.dart';
import '../shared/phrase_player.dart';

class DailyLessonScreen extends ConsumerWidget {
  const DailyLessonScreen({super.key, required this.moduleId, this.module});

  final String moduleId;
  final DailyModule? module;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<Phrase>>(
      future: ref.read(dailyRepositoryProvider).fetchPhrases(moduleId),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final phrases = snap.data ?? [];
        final title = module?.title ?? 'Daily Lesson';
        final day = module?.dayNumber;
        return PhrasePlayer(
          title: title,
          subtitle: day != null ? 'Day $day' : 'Daily',
          phrases: phrases,
          lessonId: moduleId,
          onComplete: () async {
            final userId = ref.read(currentUserIdProvider);
            if (userId != null) {
              await ref.read(dailyProgressProvider(userId).notifier).completeDay(moduleId);
            }
            await ref.read(progressProvider.notifier).completeLesson(moduleId);
            if (context.mounted) context.go('/daily');
          },
        );
      },
    );
  }
}
