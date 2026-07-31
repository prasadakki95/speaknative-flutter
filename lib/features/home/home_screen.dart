import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/language/languages.dart';
import '../../data/local/language_store.dart';
import '../../data/local/progress_store.dart';
import '../auth/auth_provider.dart';
import '../daily/daily_challenge_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) return const _LandingView();
    return const _DashboardView();
  }
}

class _LandingView extends StatelessWidget {
  const _LandingView();

  @override
  Widget build(BuildContext context) {
    final langs = getTargetLanguages();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Master Indian Languages',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Learn from native-style lessons, daily practice, and an AI conversation tutor.',
          style: TextStyle(color: AppColors.slate500, fontSize: 16),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('Start Learning Now'),
        ),
        const SizedBox(height: 32),
        ...langs.map(
          (lang) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(lang.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${lang.greeting} · Authentic local lessons'),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => context.go('/login'),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardView extends ConsumerWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final lang = ref.watch(languageProvider);
    final langInfo = languageMap[lang.targetLanguage];
    final userId = ref.watch(currentUserIdProvider);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          "Today's Mission",
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          'Learning ${langInfo?.name ?? lang.targetLanguage}',
          style: const TextStyle(color: AppColors.slate500),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(child: _StatCard(label: 'XP', value: '${progress.xp}', icon: Icons.star, color: AppColors.indigo)),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(label: 'Streak', value: '${progress.streak}', icon: Icons.local_fire_department, color: AppColors.amber)),
          ],
        ),
        const SizedBox(height: 20),
        DailyChallengeCard(
          userId: userId,
          onTap: () => context.go('/daily'),
        ),
        const SizedBox(height: 20),
        _Shortcut(
          title: 'Daily Lessons',
          subtitle: 'Continue your day-wise path',
          icon: Icons.calendar_today,
          onTap: () => context.go('/daily'),
        ),
        _Shortcut(
          title: 'AI Tutor',
          subtitle: 'Practice real conversations',
          icon: Icons.record_voice_over,
          onTap: () => context.go('/tutor'),
        ),
        _Shortcut(
          title: 'Curriculum',
          subtitle: 'Browse topic lessons',
          icon: Icons.menu_book,
          onTap: () => context.go('/lessons'),
        ),
        _Shortcut(
          title: 'Play & Practice',
          subtitle: 'Puzzles, scrambles, live challenge',
          icon: Icons.sports_esports,
          onTap: () => context.go('/play'),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          Text(label, style: const TextStyle(color: AppColors.slate500, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.indigo.withValues(alpha: 0.1),
          child: Icon(icon, color: AppColors.indigo),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
