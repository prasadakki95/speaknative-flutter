import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../data/local/bookmarks_store.dart';
import '../../data/local/language_store.dart';
import '../../data/models/models.dart';
import '../../services/tts_service.dart';

class PhrasePlayer extends ConsumerStatefulWidget {
  const PhrasePlayer({
    super.key,
    required this.title,
    required this.subtitle,
    required this.phrases,
    required this.lessonId,
    required this.onComplete,
  });

  final String title;
  final String subtitle;
  final List<Phrase> phrases;
  final String lessonId;
  final VoidCallback onComplete;

  @override
  ConsumerState<PhrasePlayer> createState() => _PhrasePlayerState();
}

class _PhrasePlayerState extends ConsumerState<PhrasePlayer> {
  int index = 0;
  bool showBreakdown = false;
  final _tts = TtsService();

  @override
  void dispose() {
    _tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.phrases.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: Text('No phrases found.')),
      );
    }

    final phrase = widget.phrases[index];
    final base = ref.watch(languageProvider).baseLanguage;
    final target = ref.watch(languageProvider).targetLanguage;
    final progress = (index + 1) / widget.phrases.length;
    final bookmarked = ref.watch(bookmarksProvider.notifier).isBookmarked(phrase.targetText);
    final native = phrase.nativeFor(base);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.subtitle, style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
            Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${index + 1}/${widget.phrases.length}',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.indigo)),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.indigo.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(phrase.phraseType, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
              ),
              const SizedBox(height: 24),
              Text(
                phrase.targetText,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 16),
              Text(native, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, color: AppColors.slate600, fontWeight: FontWeight.w500)),
              if (phrase.transliteration != null && phrase.transliteration!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(phrase.transliteration!,
                    style: const TextStyle(color: AppColors.indigo, fontFamily: 'monospace')),
              ],
              if (showBreakdown && phrase.wordBreakdown != null) ...[
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: phrase.wordBreakdown!
                      .map((w) => Chip(label: Text('${w.word}: ${w.meaning}')))
                      .toList(),
                ),
              ],
              const Spacer(),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _tts.play(phrase.targetText, target),
                    icon: const Icon(Icons.volume_up),
                    label: const Text('Listen'),
                  ),
                  if (phrase.wordBreakdown != null)
                    OutlinedButton.icon(
                      onPressed: () => setState(() => showBreakdown = !showBreakdown),
                      icon: const Icon(Icons.info_outline),
                      label: const Text('Break down'),
                    ),
                  IconButton.filledTonal(
                    onPressed: bookmarked
                        ? null
                        : () => ref.read(bookmarksProvider.notifier).save(
                              BookmarkedPhrase(
                                nativeScript: phrase.targetText,
                                baseText: native,
                                transliteration: phrase.transliteration,
                                lessonId: widget.lessonId,
                              ),
                            ),
                    icon: Icon(bookmarked ? Icons.star : Icons.star_border,
                        color: bookmarked ? AppColors.amber : null),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: index == 0
                          ? null
                          : () => setState(() {
                                index -= 1;
                                showBreakdown = false;
                              }),
                      child: const Text('Back'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (index < widget.phrases.length - 1) {
                          setState(() {
                            index += 1;
                            showBreakdown = false;
                          });
                        } else {
                          widget.onComplete();
                        }
                      },
                      child: Text(index == widget.phrases.length - 1 ? 'Complete' : 'Continue'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
