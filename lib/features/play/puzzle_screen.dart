import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../data/local/progress_store.dart';
import '../../data/static/game_data.dart';

class PuzzleScreen extends ConsumerStatefulWidget {
  const PuzzleScreen({super.key});

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen> {
  late List<PuzzlePair> pairs;
  late List<String> left;
  late List<String> right;
  String? selectedLeft;
  final matched = <String>{};
  int score = 0;

  @override
  void initState() {
    super.initState();
    pairs = List.of(puzzlePairs)..shuffle();
    left = pairs.map((p) => p.native).toList()..shuffle();
    right = pairs.map((p) => p.translation).toList()..shuffle();
  }

  void _tapLeft(String value) {
    setState(() => selectedLeft = value);
  }

  void _tapRight(String value) {
    if (selectedLeft == null) return;
    final pair = pairs.firstWhere((p) => p.native == selectedLeft);
    if (pair.translation == value) {
      setState(() {
        matched.add(selectedLeft!);
        score += 10;
        selectedLeft = null;
      });
      if (matched.length == pairs.length) {
        ref.read(progressProvider.notifier).addGameXp(score, 'puzzle');
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Puzzle Complete!'),
            content: Text('You scored $score XP'),
            actions: [
              TextButton(onPressed: () => context.go('/play'), child: const Text('Done')),
            ],
          ),
        );
      }
    } else {
      setState(() => selectedLeft = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not a match — try again')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exciting Puzzles')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Score: $score', style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('Tap a word on the left, then match it on the right',
                style: TextStyle(color: AppColors.slate500)),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: ListView(
                      children: left
                          .where((w) => !matched.contains(w))
                          .map((w) => Card(
                                color: selectedLeft == w
                                    ? AppColors.indigo.withValues(alpha: 0.15)
                                    : null,
                                child: ListTile(
                                  title: Text(w, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  onTap: () => _tapLeft(w),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ListView(
                      children: right
                          .where((t) => !matched.any((n) =>
                              pairs.firstWhere((p) => p.native == n).translation == t))
                          .map((t) => Card(
                                child: ListTile(
                                  title: Text(t),
                                  onTap: () => _tapRight(t),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
