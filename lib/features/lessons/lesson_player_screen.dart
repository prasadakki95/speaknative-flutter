import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/local/language_store.dart';
import '../../data/local/progress_store.dart';
import '../../data/models/models.dart';
import '../../data/repositories/lessons_repository.dart';
import '../shared/phrase_player.dart';

class LessonPlayerScreen extends ConsumerWidget {
  const LessonPlayerScreen({super.key, required this.lessonId, this.lesson});

  final String lessonId;
  final Lesson? lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = ref.watch(languageProvider).targetLanguage;
    final current = lesson ??
        Lesson(
          id: lessonId,
          title: 'Lesson',
          languageId: '',
          sequenceOrder: 0,
        );

    return FutureBuilder<List<Phrase>>(
      future: ref.read(lessonsRepositoryProvider).fetchVocabulary(current, target),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return PhrasePlayer(
          title: current.title,
          subtitle: 'Lesson',
          phrases: snap.data ?? [],
          lessonId: lessonId,
          onComplete: () async {
            await ref.read(progressProvider.notifier).completeLesson(lessonId);
            if (context.mounted) {
              context.pushReplacement('/quiz-complete', extra: current.title);
            }
          },
        );
      },
    );
  }
}

class QuizCompleteScreen extends StatelessWidget {
  const QuizCompleteScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.celebration, size: 72, color: Color(0xFF4F46E5)),
              const SizedBox(height: 16),
              Text('Lesson Complete!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('You\'ve mastered the basics of "$title". Incredible progress.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF64748B))),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => context.go('/lessons'),
                child: const Text('Back to Curriculum'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
