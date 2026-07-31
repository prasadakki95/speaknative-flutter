class AppLanguage {
  final String code;
  final String name;
  final String fullId;
  final String script;
  final String greeting;

  const AppLanguage({
    required this.code,
    required this.name,
    required this.fullId,
    required this.script,
    required this.greeting,
  });
}

const languageMap = <String, AppLanguage>{
  'en': AppLanguage(code: 'en', name: 'English', fullId: 'english', script: 'English', greeting: 'Hello'),
  'hi': AppLanguage(code: 'hi', name: 'Hindi', fullId: 'hindi', script: 'हिन्दी', greeting: 'Namaste'),
  'kn': AppLanguage(code: 'kn', name: 'Kannada', fullId: 'kannada', script: 'ಕನ್ನಡ', greeting: 'Namaskara'),
  'ta': AppLanguage(code: 'ta', name: 'Tamil', fullId: 'tamil', script: 'தமிழ்', greeting: 'Vanakkam'),
  'te': AppLanguage(code: 'te', name: 'Telugu', fullId: 'telugu', script: 'తెలుగు', greeting: 'Namaskaram'),
  'ml': AppLanguage(code: 'ml', name: 'Malayalam', fullId: 'malayalam', script: 'മലയാളം', greeting: 'Namaskaram'),
  'mr': AppLanguage(code: 'mr', name: 'Marathi', fullId: 'marathi', script: 'मराठी', greeting: 'Namaskar'),
};

const targetLanguageCodes = ['en', 'hi', 'kn', 'ta', 'te', 'ml', 'mr'];
const baseLanguageCodes = ['en', 'hi', 'kn', 'ta', 'te', 'ml', 'mr'];

String codeToFullId(String code) => languageMap[code]?.fullId ?? code;

String fullIdToCode(String fullId) {
  for (final entry in languageMap.entries) {
    if (entry.value.fullId == fullId) return entry.key;
  }
  return fullId;
}

List<AppLanguage> getTargetLanguages() =>
    targetLanguageCodes.map((c) => languageMap[c]!).toList();

List<AppLanguage> getBaseLanguages() =>
    baseLanguageCodes.map((c) => languageMap[c]!).toList();
