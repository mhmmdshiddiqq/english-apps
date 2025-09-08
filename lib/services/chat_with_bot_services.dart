import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

class ChatService {
  final SpeechToText _speechToText = SpeechToText();

  final ValueNotifier<bool> isListening = ValueNotifier(false);
  final ValueNotifier<String> recognizedText = ValueNotifier('');

  bool _isInitialized = false;
  String _interimText = '';

  Future<void> startListening({
    required Function(String userMessage) onFinalResult,
  }) async {
    try {
      if (_speechToText.isListening) {
        await _speechToText.stop();
        isListening.value = false;
        recognizedText.value = '';
        return;
      }

      if (!_isInitialized) {
        _isInitialized = await _speechToText.initialize(
          onStatus: (status) {
            print('🎤 STT Status: $status');
            if (status == 'notListening') {
              isListening.value = false;
            }
          },
          onError: (error) {
            print('❌ STT Error: ${error.errorMsg}');
            isListening.value = false;
            recognizedText.value = '';
          },
        );
        print('✅ STT Initialized: $_isInitialized');
      }

      if (_isInitialized) {
        print('🎧 Starting STT...');

        _interimText = '';
        recognizedText.value = '';

        await _speechToText.listen(
          onResult: (result) {
            print('🗣️ Recognized: ${result.recognizedWords}');

            _interimText = _capitalizeWords(result.recognizedWords);
            recognizedText.value = _interimText;

            if (result.finalResult) {
              final userMessage = _interimText.trim();
              _interimText = '';

              _speechToText.stop();
              isListening.value = false;
              recognizedText.value = '';

              if (userMessage.isNotEmpty) {
                onFinalResult(userMessage);
              }
            }
          },
          listenOptions: SpeechListenOptions(
            listenMode: ListenMode.dictation,
            cancelOnError: true,
            partialResults: true,
          ),
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        );

        isListening.value = true;
      } else {
        print('❌ STT not initialized');
      }
    } catch (e) {
      print('❌ Error during STT: $e');
      isListening.value = false;
      recognizedText.value = '';
    }
  }

  String _capitalizeWords(String input) {
    if (input.isEmpty) return input;

    return input
        .split(' ')
        .map((word) {
          if (word.isNotEmpty) {
            return word[0].toUpperCase() + word.substring(1).toLowerCase();
          }
          return word;
        })
        .join(' ');
  }

  Future<void> stopListening() async {
    try {
      if (_speechToText.isListening) {
        await _speechToText.stop();
      }
      isListening.value = false;
      recognizedText.value = '';
      _interimText = '';
      print('✅ STT stopped');
    } catch (e) {
      print('❌ Stop Error: $e');
    }
  }

  Future<bool> isAvailable() async {
    return await _speechToText.initialize();
  }

  Future<List<LocaleName>> getLocales() async {
    return await _speechToText.locales();
  }

  void dispose() {
    stopListening();
    isListening.dispose();
    recognizedText.dispose();
  }
}
