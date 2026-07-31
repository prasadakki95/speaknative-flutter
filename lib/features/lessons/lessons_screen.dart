import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../data/local/language_store.dart';
import '../../data/local/progress_store.dart';
import '../../data/models/models.dart';
import '../../data/repositories/lessons_repository.dart';
import '../auth/auth_provider.dart';

class LessonsScreen extends ConsumerWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) {
      return Center(
        child: FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('Sign in for Curriculum'),
        ),
      );
    }

    final target = ref.watch(languageProvider).targetLanguage;
    final progress = ref.watch(progressProvider);

    return FutureBuilder<List<Lesson>>(
      future: ref.read(lessonsRepositoryProvider).fetchLessons(target),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final lessons = snap.data ?? [];
        final completed = lessons.where((l) => progress.completedLessons.contains(l.id)).length;
        final pct = lessons.isEmpty ? 0.0 : completed / lessons.length;

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Curriculum',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text('Master the essentials, step by step.',
                style: TextStyle(color: AppColors.slate500)),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: pct, minHeight: 8, borderRadius: BorderRadius.circular(8)),
            const SizedBox(height: 8),
            Text('${(pct * 100).round()}% · Streak ${progress.streak} days',
                style: const TextStyle(color: AppColors.slate500, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            if (lessons.isEmpty)
              const Center(child: Text('No lessons available for this language yet.'))
            else
              ...lessons.asMap().entries.map((entry) {
                final i = entry.key;
                final lesson = entry.value;
                final done = progress.completedLessons.contains(lesson.id);
                final locked = i > 0 &&
                    !progress.completedLessons.contains(lessons[i - 1].id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: locked ? AppColors.slate50 : Colors.white,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: Text(lesson.icon ?? '📚', style: const TextStyle(fontSize: 28)),
                    title: Text(lesson.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: locked ? AppColors.slate400 : AppColors.slate900,
                        )),
                    subtitle: Text('${lesson.phraseCount} essential phrases',
                        style: TextStyle(color: locked ? AppColors.slate300 : AppColors.slate500)),
                    trailing: Icon(
                      locked
                          ? Icons.lock
                          : done
                              ? Icons.check_circle
                              : Icons.arrow_forward,
                      color: locked
                          ? AppColors.slate400
                          : done
                              ? AppColors.emerald
                              : AppColors.indigo,
                    ),
                    onTap: locked ? null : () => context.push('/lesson/${lesson.id}', extra: lesson),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}
