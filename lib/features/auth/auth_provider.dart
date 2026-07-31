import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/supabase/supabase_init.dart';
import '../../data/local/language_store.dart';

final authStateProvider = StreamProvider<AuthState>((ref) {
  return supabase.auth.onAuthStateChange;
});

final sessionProvider = Provider<Session?>((ref) {
  final auth = ref.watch(authStateProvider);
  return auth.maybeWhen(
    data: (state) => state.session ?? supabase.auth.currentSession,
    orElse: () => supabase.auth.currentSession,
  );
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(sessionProvider)?.user.id;
});

class AuthController {
  AuthController(this.ref);
  final Ref ref;

  Future<void> signInWithGoogle() async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.supabase.speaknative://login-callback/',
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  Future<void> loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    final data = await supabase
        .from('profiles')
        .select('base_language, target_language, has_onboarded')
        .eq('id', user.id)
        .maybeSingle();
    ref.read(languageProvider.notifier).syncFromProfile(data);
  }
}

final authControllerProvider = Provider((ref) => AuthController(ref));
