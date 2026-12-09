import 'package:speech_to_text/speech_to_text.dart';

/// Voice dictation with visible fallback.
/// Returns transcribed text or null when unavailable/denied.
class VoiceMic {
  static final SpeechToText _stt = SpeechToText();

  static Future<String?> transcribeOnce() async {
    try {
      final ok = await _stt.initialize();
      if (!ok || !_stt.isAvailable) return null;
      String? result;
      await _stt.listen(
        onResult: (r) {
          if (r.finalResult) result = r.recognizedWords;
        },
        localeId: 'es_ES',
      );
      await Future.delayed(const Duration(seconds: 4));
      await _stt.stop();
      final t = (result ?? '').trim();
      return t.isEmpty ? null : t;
    } catch (_) {
      return null;
    }
  }
}
