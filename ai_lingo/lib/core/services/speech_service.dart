import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  final FlutterTts tts = FlutterTts();
  bool isReady = false;

  Future<void> setup() async {
    await tts.setLanguage('en-US');
    await tts.setSpeechRate(0.42);
    await tts.setPitch(1.0);
    await tts.setVolume(1.0);

    final voices = await tts.getVoices;
    final american = <Map<String, String>>[];
    for (final voice in voices) {
      final locale = voice['locale'].toString().replaceAll('_', '-');
      if (locale.toLowerCase() == 'en-us') {
        american.add({
          'name': voice['name'].toString(),
          'locale': voice['locale'].toString(),
        });
      }
    }

    Map<String, String>? best;
    for (final voice in american) {
      final name = voice['name']!.toLowerCase();
      if (name.contains('network') || name.contains('neural')) {
        best = voice;
        break;
      }
    }
    best ??= american.isNotEmpty ? american.first : null;
    if (best != null) await tts.setVoice(best);

    isReady = true;
  }

  Future<void> speak(String text) async {
    try {
      if (!isReady) await setup();
      await tts.stop();
      await tts.speak(text);
    } catch (e) {
      isReady = false;
    }
  }

  Future<void> stop() async {
    await tts.stop();
  }
}
