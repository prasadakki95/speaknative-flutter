import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/supabase/supabase_init.dart';
import 'features/auth/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    await dotenv.load(fileName: '.env.example');
  }

  await initSupabase();

  final container = ProviderContainer();
  // Prefetch profile when a session already exists.
  final session = container.read(sessionProvider);
  if (session != null) {
    await container.read(authControllerProvider).loadProfile();
  }

  container.listen(sessionProvider, (prev, next) {
    if (next != null && prev?.user.id != next.user.id) {
      container.read(authControllerProvider).loadProfile();
    }
  });

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SpeakNativeApp(),
    ),
  );
}
