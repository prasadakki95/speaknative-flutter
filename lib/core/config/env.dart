import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? 'https://placeholder.supabase.co';

  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ?? 'placeholder-key';

  static String get apiBaseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'https://www.speaknative.in';

  static bool get isConfigured =>
      !supabaseUrl.contains('your-project') &&
      !supabaseUrl.contains('placeholder') &&
      supabaseAnonKey != 'your-anon-key' &&
      supabaseAnonKey != 'placeholder-key';
}
