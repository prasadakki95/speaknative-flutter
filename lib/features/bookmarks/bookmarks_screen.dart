import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../data/local/bookmarks_store.dart';
import '../../data/local/language_store.dart';
import '../../services/tts_service.dart';
import '../auth/auth_provider.dart';

class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  final tts = TtsService();

  @override
  void dispose() {
    tts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (session == null) {
      return Center(
        child: FilledButton(
          onPressed: () => context.go('/login'),
          child: const Text('Sign in for Bookmarks'),
        ),
      );
    }

    final bookmarks = ref.watch(bookmarksProvider);
    final target = ref.watch(languageProvider).targetLanguage;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Saved Phrases',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        const Text('Your personal curriculum.', style: TextStyle(color: AppColors.slate500)),
        const SizedBox(height: 20),
        if (bookmarks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Column(
              children: [
                Icon(Icons.bookmark_border, size: 48, color: AppColors.slate300),
                SizedBox(height: 12),
                Text('No Bookmarks Yet', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                SizedBox(height: 6),
                Text('Tap the star icon during a lesson to save phrases here.',
                    textAlign: TextAlign.center, style: TextStyle(color: AppColors.slate400)),
              ],
            ),
          )
        else
          ...bookmarks.map(
            (b) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(b.nativeScript, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(b.baseText),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => tts.play(b.nativeScript, target),
                      icon: const Icon(Icons.volume_up),
                    ),
                    IconButton(
                      onPressed: () =>
                          ref.read(bookmarksProvider.notifier).remove(b.nativeScript),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
