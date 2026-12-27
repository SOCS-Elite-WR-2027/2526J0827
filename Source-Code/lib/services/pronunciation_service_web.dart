import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<bool> speakText(String text, {bool slow = false}) async {
  try {
    final synth = web.window.speechSynthesis;
    synth.cancel();
    final utterance = web.SpeechSynthesisUtterance(text)
      ..lang = 'en-US'
      ..rate = slow ? 0.76 : 0.95
      ..pitch = 1.0;

    final voices = synth.getVoices().toDart;
    for (final voice in voices) {
      if (voice.lang.toLowerCase().startsWith('en-')) {
        utterance.voice = voice;
        break;
      }
    }

    synth.speak(utterance);
    return true;
  } catch (_) {
    return false;
  }
}
