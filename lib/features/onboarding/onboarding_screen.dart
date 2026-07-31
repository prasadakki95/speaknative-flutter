import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/language/languages.dart';
import '../../data/local/language_store.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int step = 0;
  String? base;
  String? target;

  @override
  Widget build(BuildContext context) {
    final langs = getBaseLanguages();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                step == 0 ? 'I speak...' : 'I want to learn...',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                step == 0
                    ? 'Select the language you are most comfortable with'
                    : 'Pick the language you would like to master',
                style: const TextStyle(color: AppColors.slate500),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  itemCount: langs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final lang = langs[i];
                    final selected =
                        step == 0 ? base == lang.code : target == lang.code;
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: selected ? AppColors.indigo : AppColors.slate200,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      title: Text('${lang.name} (${lang.script})'),
                      subtitle: Text(lang.greeting),
                      trailing: selected
                          ? const Icon(Icons.check_circle, color: AppColors.indigo)
                          : null,
                      onTap: () => setState(() {
                        if (step == 0) {
                          base = lang.code;
                        } else {
                          target = lang.code;
                        }
                      }),
                    );
                  },
                ),
              ),
              Row(
                children: [
                  if (step > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => step = 0),
                        child: const Text('Back'),
                      ),
                    ),
                  if (step > 0) const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        if (step == 0) {
                          if (base == null) return;
                          setState(() => step = 1);
                          return;
                        }
                        if (base == null || target == null) return;
                        await ref
                            .read(languageProvider.notifier)
                            .setLanguages(base!, target!);
                      },
                      child: Text(step == 0 ? 'Continue' : 'Start Learning'),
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
