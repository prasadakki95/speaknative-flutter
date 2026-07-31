import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import '../core/config/env.dart';
import '../core/supabase/supabase_init.dart';

class TtsService {
  final _player = AudioPlayer();

  Future<void> play(String text, String languageCode) async {
    if (text.trim().isEmpty) return;
    final session = supabase.auth.currentSession;
    final token = session?.accessToken;

    try {
      if (token != null) {
        final res = await http.post(
          Uri.parse('${Env.apiBaseUrl}/api/sarvam-tts'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'text': text,
            'language_code': languageCode,
          }),
        );
        if (res.statusCode == 200) {
          final body = jsonDecode(res.body) as Map<String, dynamic>;
          final b64 = body['audio'] as String? ?? body['audioBase64'] as String?;
          if (b64 != null) {
            final bytes = base64Decode(b64);
            await _player.setAudioSource(_BytesSource(bytes));
            await _player.play();
            return;
          }
        }
      }
    } catch (_) {}

    // Fallback: Google Translate TTS URL (best-effort)
    try {
      final uri = Uri.parse(
        'https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob'
        '&q=${Uri.encodeComponent(text)}&tl=$languageCode',
      );
      await _player.setUrl(uri.toString());
      await _player.play();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}

class _BytesSource extends StreamAudioSource {
  final Uint8List bytes;
  _BytesSource(this.bytes);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    start ??= 0;
    end ??= bytes.length;
    return StreamAudioResponse(
      sourceLength: bytes.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(bytes.sublist(start, end)),
      contentType: 'audio/mpeg',
    );
  }
}
