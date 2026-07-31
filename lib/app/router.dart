import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/local/language_store.dart';
import '../data/models/models.dart';
import '../features/auth/auth_provider.dart';
import '../features/auth/login_screen.dart';
import '../features/bookmarks/bookmarks_screen.dart';
import '../features/daily/daily_lesson_screen.dart';
import '../features/daily/daily_timeline_screen.dart';
import '../features/home/home_screen.dart';
import '../features/lessons/lesson_player_screen.dart';
import '../features/lessons/lessons_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/play/live_challenge_screen.dart';
import '../features/play/play_screen.dart';
import '../features/play/puzzle_screen.dart';
import '../features/play/scramble_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/tutor/tutor_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);
  final needsOnboarding = ref.watch(languageProvider).needsOnboarding;

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/',
    refreshListenable: _RouterRefresh(ref),
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login';
      final onboarding = state.matchedLocation == '/onboarding';
      final isAuthed = session != null;

      if (isAuthed && needsOnboarding && !onboarding) {
        return '/onboarding';
      }
      if (isAuthed && onboarding && !needsOnboarding) {
        return '/';
      }
      if (isAuthed && loggingIn) return '/';
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/daily', builder: (_, __) => const DailyTimelineScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/tutor', builder: (_, __) => const TutorScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/lessons', builder: (_, __) => const LessonsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/play', builder: (_, __) => const PlayScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/bookmarks', builder: (_, __) => const BookmarksScreen()),
          ]),
        ],
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (context, state) {
          final lesson = state.extra as Lesson?;
          return LessonPlayerScreen(
            lessonId: state.pathParameters['id']!,
            lesson: lesson,
          );
        },
      ),
      GoRoute(
        path: '/daily-lesson/:id',
        builder: (context, state) {
          final module = state.extra as DailyModule?;
          return DailyLessonScreen(
            moduleId: state.pathParameters['id']!,
            module: module,
          );
        },
      ),
      GoRoute(
        path: '/quiz-complete',
        builder: (context, state) =>
            QuizCompleteScreen(title: state.extra as String? ?? 'Lesson'),
      ),
      GoRoute(path: '/puzzle', builder: (_, __) => const PuzzleScreen()),
      GoRoute(path: '/scramble', builder: (_, __) => const ScrambleScreen()),
      GoRoute(path: '/live-challenge', builder: (_, __) => const LiveChallengeScreen()),
    ],
  );
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this.ref) {
    ref.listen(sessionProvider, (_, __) => notifyListeners());
    ref.listen(languageProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}
