import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../data/local/language_store.dart';
import '../../data/local/progress_store.dart';
import '../../data/static/tutor_coach.dart';
import '../../services/stt_service.dart';
import '../../services/tts_service.dart';
import '../auth/auth_provider.dart';

class TutorScreen extends ConsumerStatefulWidget {
  const TutorScreen({super.key});

  @override
  ConsumerState<TutorScreen> createState() => _TutorScreenState();
}

class _TutorScreenState extends ConsumerState<TutorScreen> {
  String? scenarioId;
  final messages = <({bool isUser, String text})>[];
  final controller = TextEditingController();
  int turnIndex = 0;
  bool recording = false;
  final tts = TtsService();
  final stt = SttService();

  @override
  void dispose() {
    controller.dispose();
    tts.dispose();
    super.dispose();
  }

  void _openScenario(String id) {
    final lang = ref.read(languageProvider).targetLanguage;
    final opening = localCoachTurn(
      scenarioId: id,
      langCode: lang,
      userText: '',
      turnIndex: 0,
    );
    setState(() {
      scenarioId = id;
      turnIndex = 0;
      messages
        ..clear()
        ..add((isUser: false, text: opening.reply));
    });
    tts.play(opening.reply, lang);
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty || scenarioId == null) return;
    final lang = ref.read(languageProvider).targetLanguage;
    setState(() {
      messages.add((isUser: true, text: text.trim()));
      turnIndex += 1;
    });
    controller.clear();
    final turn = localCoachTurn(
      scenarioId: scenarioId!,
      langCode: lang,
      userText: text.trim(),
      turnIndex: turnIndex,
    );
    setState(() => messages.add((isUser: false, text: turn.reply)));
    await tts.play(turn.reply, lang);
    await ref.read(progressProvider.notifier).addGameXp(6, 'challenge');
  }

  Future<void> _toggleMic() async {
    final lang = ref.read(languageProvider).targetLanguage;
    if (!recording) {
      final ok = await stt.hasPermission();
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission required')),
          );
        }
        return;
      }
      await stt.start();
      setState(() => recording = true);
    } else {
      setState(() => recording = false);
      final text = await stt.stopAndTranscribe(lang);
      if (text != null && text.isNotEmpty) {
        await _send(text);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (session == null) {
      return Center(
        child: FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('Sign in for Tutor'),
        ),
      );
    }

    if (scenarioId == null) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('AI Tutor',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text('Pick a scenario and practice with Maya',
              style: TextStyle(color: AppColors.slate500)),
          const SizedBox(height: 20),
          ...tutorScenarios.map(
            (s) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Text(s.emoji, style: const TextStyle(fontSize: 28)),
                title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(s.description),
                trailing: const Icon(Icons.play_arrow),
                onTap: () => _openScenario(s.id),
              ),
            ),
          ),
        ],
      );
    }

    final scenario = getScenario(scenarioId!)!;
    final lang = ref.watch(languageProvider).targetLanguage;
    final quick = getQuickReplies(scenarioId!, lang);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => scenarioId = null),
                icon: const Icon(Icons.arrow_back),
              ),
              Text('${scenario.emoji} ${scenario.title}',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  await ref.read(progressProvider.notifier).addGameXp(20, 'challenge');
                  setState(() => scenarioId = null);
                },
                child: const Text('End'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            itemBuilder: (_, i) {
              final m = messages[i];
              return Align(
                alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: m.isUser ? AppColors.indigo : AppColors.slate50,
                    borderRadius: BorderRadius.circular(16),
                    border: m.isUser ? null : Border.all(color: AppColors.slate200),
                  ),
                  child: Text(
                    m.text,
                    style: TextStyle(color: m.isUser ? Colors.white : AppColors.slate900),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: quick
                  .map((q) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(label: Text(q), onPressed: () => _send(q)),
                      ))
                  .toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              IconButton.filledTonal(
                onPressed: _toggleMic,
                icon: Icon(recording ? Icons.stop : Icons.mic),
                style: IconButton.styleFrom(
                  backgroundColor: recording ? Colors.red.shade100 : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(hintText: 'Type your reply...'),
                  onSubmitted: _send,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () => _send(controller.text),
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
