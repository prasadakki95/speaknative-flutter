import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/supabase/supabase_init.dart';

class LanguagePrefs {
  final String baseLanguage;
  final String targetLanguage;
  final bool needsOnboarding;

  const LanguagePrefs({
    this.baseLanguage = 'en',
    this.targetLanguage = 'kn',
    this.needsOnboarding = false,
  });

  LanguagePrefs copyWith({
    String? baseLanguage,
    String? targetLanguage,
    bool? needsOnboarding,
  }) {
    return LanguagePrefs(
      baseLanguage: baseLanguage ?? this.baseLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      needsOnboarding: needsOnboarding ?? this.needsOnboarding,
    );
  }
}

class LanguageNotifier extends StateNotifier<LanguagePrefs> {
  LanguageNotifier() : super(const LanguagePrefs()) {
    _loadLocal();
  }

  Future<void> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      baseLanguage: prefs.getString('baseLanguage') ?? 'en',
      targetLanguage: prefs.getString('targetLanguage') ?? 'kn',
    );
  }

  Future<void> _persistLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('baseLanguage', state.baseLanguage);
    await prefs.setString('targetLanguage', state.targetLanguage);
  }

  Future<void> _persistProfile({bool? hasOnboarded}) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    await supabase.from('profiles').update({
      'base_language': state.baseLanguage,
      'target_language': state.targetLanguage,
      if (hasOnboarded != null) 'has_onboarded': hasOnboarded,
    }).eq('id', user.id);
  }

  void syncFromProfile(Map<String, dynamic>? profile) {
    if (profile == null) return;
    final base = profile['base_language'] as String?;
    final target = profile['target_language'] as String?;
    final hasOnboarded = profile['has_onboarded'] as bool? ?? false;
    final needs = !(hasOnboarded &&
        (base?.isNotEmpty ?? false) &&
        (target?.isNotEmpty ?? false));
    state = state.copyWith(
      baseLanguage: base ?? state.baseLanguage,
      targetLanguage: target ?? state.targetLanguage,
      needsOnboarding: needs,
    );
    _persistLocal();
  }

  Future<void> setBaseLanguage(String code) async {
    state = state.copyWith(baseLanguage: code);
    await _persistLocal();
    await _persistProfile();
  }

  Future<void> setTargetLanguage(String code) async {
    state = state.copyWith(targetLanguage: code);
    await _persistLocal();
    await _persistProfile();
  }

  Future<void> setLanguages(String base, String target) async {
    state = state.copyWith(
      baseLanguage: base,
      targetLanguage: target,
      needsOnboarding: false,
    );
    await _persistLocal();
    await _persistProfile(hasOnboarded: true);
  }

  void setNeedsOnboarding(bool value) {
    state = state.copyWith(needsOnboarding: value);
  }
}

final languageProvider =
    StateNotifierProvider<LanguageNotifier, LanguagePrefs>((ref) {
  return LanguageNotifier();
});
