import 'package:audioplayers/audioplayers.dart';
import 'package:wordiva/services/pronunciation_service.dart';

/// Plays Dictionary API pronunciation audio with a text-to-speech fallback.
class DictionaryAudioService {
  DictionaryAudioService({
    AudioPlayer? player,
    this.pronunciation = const PronunciationService(),
  }) : _player = player ?? AudioPlayer(),
       _ownsPlayer = player == null;

  final AudioPlayer _player;
  final bool _ownsPlayer;
  final PronunciationService pronunciation;

  Future<bool> play(String url, {required String fallbackWord}) async {
    try {
      await _player.stop();
      await _player.play(UrlSource(url));
      return true;
    } catch (_) {
      return pronunciation.speak(fallbackWord);
    }
  }

  Future<bool> speak(String word) => pronunciation.speak(word);

  Future<void> stop() async {
    await _player.stop();
  }

  void dispose() {
    if (_ownsPlayer) {
      _player.dispose();
    }
  }
}
