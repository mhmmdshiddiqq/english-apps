import 'package:flutter_tts/flutter_tts.dart';

class WordsServices {
  final FlutterTts flutterTts = FlutterTts();

  Future<void> speakWord(String text) async {
    try {
      if (text.isNotEmpty) {
        await flutterTts.setLanguage('en-US');
        await flutterTts.speak(text);
      }
    } catch (e) {
      throw e.toString();
    }
  }
}
