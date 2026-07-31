import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/language/languages.dart';
import '../../core/supabase/supabase_init.dart';
import '../../data/local/language_store.dart';
import '../../data/local/progress_store.dart';
import '../../data/static/game_data.dart';
class LiveChallengeScreen extends ConsumerStatefulWidget {
  const LiveChallengeScreen({super.key});

  @override
  ConsumerState<LiveChallengeScreen> createState() => _LiveChallengeScreenState();
}

class _LiveChallengeScreenState extends ConsumerState<LiveChallengeScreen> {
  bool started = false;
  int index = 0;
  int score = 0;
  int correct = 0;
  int seconds = 10;
  Timer? timer;
  List<Map<String, dynamic>> leaderboard = [];

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      started = true;
      index = 0;
      score = 0;
      correct = 0;
    });
    _startTimer();
    _loadLeaderboard();
  }

  void _startTimer() {
    timer?.cancel();
    seconds = 10;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds <= 1) {
        t.cancel();
        _answer(-1);
      } else {
        setState(() => seconds -= 1);
      }
    });
  }

  Future<void> _loadLeaderboard() async {
    try {
      final today = DateTime.now().toIso8601String().split('T').first;
      final data = await supabase
          .from('challenge_scores')
          .select()
          .eq('challenge_date', today)
          .order('score', ascending: false)
          .limit(10);
      setState(() => leaderboard = List<Map<String, dynamic>>.from(data as List));
    } catch (_) {}
  }

  Future<void> _finish() async {
    timer?.cancel();
    final user = supabase.auth.currentUser;
    final lang = ref.read(languageProvider).targetLanguage;
    if (user != null) {
      try {
        final today = DateTime.now().toIso8601String().split('T').first;
        await supabase.from('challenge_scores').upsert({
          'user_id': user.id,
          'user_name': user.userMetadata?['full_name'] ?? user.email ?? 'Player',
          'avatar_url': user.userMetadata?['avatar_url'],
          'score': score,
          'language_id': codeToFullId(lang),
          'challenge_date': today,
        }, onConflict: 'user_id,challenge_date');
      } catch (_) {}
    }
    await ref.read(progressProvider.notifier).addGameXp(score, 'challenge');
    await _loadLeaderboard();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Challenge Complete!'),
        content: Text('$correct of ${liveQuestions.length} correct · Score $score'),
        actions: [
          TextButton(onPressed: () => context.go('/play'), child: const Text('Done')),
        ],
      ),
    );
  }

  void _answer(int optionIndex) {
    final q = liveQuestions[index];
    if (optionIndex == q.correctIndex) {
      correct += 1;
      score += 10 + seconds;
    }
    if (index >= liveQuestions.length - 1) {
      _finish();
      return;
    }
    setState(() => index += 1);
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    if (!started) {
      return Scaffold(
        appBar: AppBar(title: const Text('Live Challenge')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Today's Challenge",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text('10 questions · 10 seconds each · Speed bonus',
                  style: TextStyle(color: AppColors.slate500)),
              const SizedBox(height: 24),
              FilledButton(onPressed: _start, child: const Text('Start Challenge')),
              const SizedBox(height: 24),
              const Text("Today's Leaderboard", style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Expanded(
                child: FutureBuilder(
                  future: _loadLeaderboard(),
                  builder: (_, __) {
                    if (leaderboard.isEmpty) {
                      return const Text('No scores yet today. Be the first!',
                          style: TextStyle(color: AppColors.slate400));
                    }
                    return ListView.builder(
                      itemCount: leaderboard.length,
                      itemBuilder: (_, i) {
                        final row = leaderboard[i];
                        return ListTile(
                          leading: Text('#${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          title: Text(row['user_name']?.toString() ?? 'Player'),
                          trailing: Text('${row['score']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    final q = liveQuestions[index];
    return Scaffold(
      appBar: AppBar(title: Text('Q ${index + 1}/${liveQuestions.length}')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('$seconds',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: AppColors.indigo)),
            const SizedBox(height: 16),
            Text(q.prompt, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 24),
            ...q.options.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    onPressed: () => _answer(e.key),
                    child: Align(alignment: Alignment.centerLeft, child: Text(e.value)),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
