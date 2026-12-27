import 'package:wordiva/services/pronunciation_service_stub.dart'
    if (dart.library.js_interop) 'package:wordiva/services/pronunciation_service_web.dart'
    as impl;

/// Platform-aware English pronunciation helper.
///
/// Uses the Web Speech API in modern browsers when available and falls back
/// gracefully to visual syllable cadence feedback on other platforms/tests.
class PronunciationService {
  const PronunciationService();

  Future<bool> speak(String text, {bool slow = false}) {
    return impl.speakText(text, slow: slow);
  }
}
