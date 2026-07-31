import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../data/local/language_store.dart';
import '../../data/models/models.dart';
import '../../data/repositories/daily_repository.dart';

class DailyChallengeCard extends ConsumerWidget {
  const DailyChallengeCard({super.key, required this.userId, this.onTap});

  final String? userId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final target = ref.watch(languageProvider).targetLanguage;
    return FutureBuilder<DailyChallenge?>(
      future: ref.read(dailyRepositoryProvider).fetchTodayChallenge(target),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.indigo.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(24),
            ),
          );
        }
        final challenge = snap.data;
        final progress = ref.watch(dailyProgressProvider(userId));
        final completed = challenge != null &&
            progress.challenges.contains(challenge.id);

        if (challenge == null) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.slate50,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.slate200),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's Challenge", style: TextStyle(fontWeight: FontWeight.w800)),
                SizedBox(height: 8),
                Text('No challenge for today. Check back tomorrow!',
                    style: TextStyle(color: AppColors.slate400)),
              ],
            ),
          );
        }

        return InkWell(
          onTap: completed ? null : onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: completed
                  ? null
                  : LinearGradient(colors: [
                      AppColors.indigo.withValues(alpha: 0.08),
                      const Color(0xFF8B5CF6).withValues(alpha: 0.08),
                    ]),
              color: completed ? const Color(0xFFECFDF5) : null,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: completed ? const Color(0xFFA7F3D0) : AppColors.indigo.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      completed ? 'Completed!' : "Today's Challenge",
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: completed ? AppColors.emerald : AppColors.indigo,
                      ),
                    ),
                    const Spacer(),
                    if (!completed)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text('+${challenge.xpReward} XP',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(challenge.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                const SizedBox(height: 4),
                Text(challenge.description, style: const TextStyle(color: AppColors.slate600)),
                if (!completed) ...[
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Text('Start Challenge', style: TextStyle(color: AppColors.indigo, fontWeight: FontWeight.w700)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, size: 16, color: AppColors.indigo),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
