import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../data/local/progress_store.dart';
import '../../data/static/game_data.dart';

class ScrambleScreen extends ConsumerStatefulWidget {
  const ScrambleScreen({super.key});

  @override
  ConsumerState<ScrambleScreen> createState() => _ScrambleScreenState();
}

class _ScrambleScreenState extends ConsumerState<ScrambleScreen> {
  int index = 0;
  int correct = 0;
  int seconds = 25;
  Timer? timer;
  late List<String> pool;
  final built = <String>[];

  ScrambleItem get current => scrambleItems[index];

  @override
  void initState() {
    super.initState();
    _resetRound();
  }

  void _resetRound() {
    timer?.cancel();
    built.clear();
    pool = List.of(current.words)..shuffle();
    seconds = 25;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds <= 1) {
        t.cancel();
        _next(false);
      } else {
        setState(() => seconds -= 1);
      }
    });
    setState(() {});
  }

  void _next(bool wasCorrect) {
    if (wasCorrect) correct += 1;
    if (index >= scrambleItems.length - 1) {
      timer?.cancel();
      final xp = correct * 8;
      ref.read(progressProvider.notifier).addGameXp(xp, 'scramble');
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Scramble Complete!'),
          content: Text('$correct of ${scrambleItems.length} correct · +$xp XP'),
          actions: [
            TextButton(onPressed: () => context.go('/play'), child: const Text('Done')),
          ],
        ),
      );
      return;
    }
    setState(() => index += 1);
    _resetRound();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Word Scramble (${index + 1}/${scrambleItems.length})')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('$seconds s', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.indigo)),
            const SizedBox(height: 8),
            const Text('Tap words below to build the sentence', style: TextStyle(color: AppColors.slate500)),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 72),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Wrap(
                  spacing: 8,
                  children: built
                      .map((w) => ActionChip(
                            label: Text(w),
                            onPressed: () => setState(() {
                              built.remove(w);
                              pool.add(w);
                            }),
                          ))
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: pool
                  .map((w) => FilledButton.tonal(
                        onPressed: () {
                          setState(() {
                            pool.remove(w);
                            built.add(w);
                          });
                          if (built.length == current.words.length) {
                            final ok = built.join(' ') == current.sentence;
                            _next(ok);
                          }
                        },
                        child: Text(w),
                      ))
                  .toList(),
            ),
            const Spacer(),
            TextButton(onPressed: () => _next(false), child: const Text('Skip this one')),
          ],
        ),
      ),
    );
  }
}
