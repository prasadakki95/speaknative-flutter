import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../data/local/progress_store.dart';
import '../auth/auth_provider.dart';

class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) {
      return Center(
        child: FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('Sign in to Play'),
        ),
      );
    }

    final progress = ref.watch(progressProvider);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Play & Practice',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        const Text('Sharpen your skills with fun, interactive games',
            style: TextStyle(color: AppColors.slate500)),
        const SizedBox(height: 20),
        Row(
          children: [
            _MiniStat('XP', '${progress.xp}'),
            _MiniStat('Streak', '${progress.streak}'),
            _MiniStat('Games', '${progress.totalGamesPlayed}'),
          ],
        ),
        const SizedBox(height: 20),
        _GameCard(
          title: 'Exciting Puzzles',
          subtitle: 'Match pairs and test vocabulary',
          icon: Icons.extension,
          onTap: () => context.push('/puzzle'),
        ),
        _GameCard(
          title: 'Word Scrambles',
          subtitle: 'Rearrange words before time runs out',
          icon: Icons.shuffle,
          onTap: () => context.push('/scramble'),
        ),
        _GameCard(
          title: 'Live Challenges',
          subtitle: 'Rapid-fire quiz and climb the leaderboard',
          icon: Icons.bolt,
          onTap: () => context.push('/live-challenge'),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.slate50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
            Text(label, style: const TextStyle(color: AppColors.slate400, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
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
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: AppColors.indigo.withValues(alpha: 0.1),
          child: Icon(icon, color: AppColors.indigo),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward),
        onTap: onTap,
      ),
    );
  }
}
