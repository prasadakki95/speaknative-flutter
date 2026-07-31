import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../core/config/env.dart';
import '../core/supabase/supabase_init.dart';

class SttService {
  final _recorder = AudioRecorder();
  String? _path;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    _path = '${dir.path}/sn_stt_${DateTime.now().millisecondsSinceEpoch}.wav';
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: 16000,
        numChannels: 1,
      ),
      path: _path!,
    );
  }

  Future<String?> stopAndTranscribe(String languageCode) async {
    final path = await _recorder.stop();
    final filePath = path ?? _path;
    if (filePath == null) return null;

    final session = supabase.auth.currentSession;
    final token = session?.accessToken;
    if (token == null) return null;

    final bytes = await File(filePath).readAsBytes();
    final res = await http.post(
      Uri.parse('${Env.apiBaseUrl}/api/sarvam-stt'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'audio_base64': base64Encode(bytes),
        'language_code': languageCode,
        'encoding': 'wav',
      }),
    );
    if (res.statusCode != 200) return null;
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    return body['transcript'] as String? ?? body['text'] as String?;
  }

  Future<void> cancel() async {
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
  }
}
