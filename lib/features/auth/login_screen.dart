import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme.dart';
import '../../core/config/env.dart';
import 'auth_provider.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Icon(Icons.auto_awesome, color: AppColors.indigo, size: 48),
              const SizedBox(height: 16),
              Text(
                'SpeakNative',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                message ?? 'Sign in to continue learning Indian languages.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.slate500, fontSize: 16),
              ),
              if (!Env.isConfigured) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Configure SUPABASE_URL and SUPABASE_ANON_KEY in .env to enable Google sign-in.',
                    style: TextStyle(color: AppColors.slate600, fontSize: 13),
                  ),
                ),
              ],
              const Spacer(),
              FilledButton.icon(
                onPressed: Env.isConfigured
                    ? () => ref.read(authControllerProvider).signInWithGoogle()
                    : null,
                icon: const Icon(Icons.login),
                label: const Text('Continue with Google'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
