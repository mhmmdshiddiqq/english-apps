import 'dart:math';

import 'package:aplikasi_bahasa_inggris/models/quiz_models.dart';

class QuizService {
  static final List<Map<String, String>> _sentences = [
    {
      "english": "The quick brown fox jumps over the lazy dog",
      "bahasa": "Rubah coklat cepat melompati anjing malas",
    },
    {
      "english": "She sells seashells by the seashore",
      "bahasa": "Dia menjual kerang laut di tepi pantai",
    },
    {
      "english":
          "How much wood would a woodchuck chuck if a woodchuck could chuck wood",
      "bahasa":
          "Berapa banyak kayu yang akan dilempar woodchuck jika woodchuck bisa melempar kayu",
    },
    {
      "english": "Peter Piper picked a peck of pickled peppers",
      "bahasa": "Peter Piper memetik sejumlah lada acar",
    },
    {
      "english": "I scream, you scream, we all scream for ice cream",
      "bahasa":
          "Aku berteriak, kamu berteriak, kita semua berteriak minta es krim",
    },
  ];

  static List<QuizSentence> generateRandomQuiz() {
    final random = Random();
    final shuffledSentences = List<Map<String, String>>.from(_sentences);
    shuffledSentences.shuffle(random);

    return shuffledSentences
        .map(
          (sentence) => QuizSentence(
            text: sentence["english"] ?? "",
            translation: sentence["bahasa"] ?? "",
            id: "${DateTime.now().millisecondsSinceEpoch}${random.nextInt(1000)}",
          ),
        )
        .toList();
  }

  static bool checkPronunciation(String original, String spoken) {
    if (spoken.isEmpty) return false;

    double accuracy = calculateAccuracy(original, spoken);
    return accuracy >= 0.7;
  }

  static double calculateAccuracy(String original, String spoken) {
    if (spoken.isEmpty) return 0.0;
    if (original.isEmpty) return 0.0;
    print('Original: "$original" (${original.length} chars)');
    print('Spoken: "$spoken" (${spoken.length} chars)');

    String normalizeText(String text) {
      return text.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), '').trim();
    }

    final normalizedOriginal = normalizeText(original);
    final normalizedSpoken = normalizeText(spoken);

    int distance = _levenshteinDistance(normalizedOriginal, normalizedSpoken);
    int maxLength =
        normalizedOriginal.length > normalizedSpoken.length
            ? normalizedOriginal.length
            : normalizedSpoken.length;

    if (maxLength == 0) return 100.0;

    print(
      'Normalized Original: "$normalizedOriginal" (${normalizedOriginal.length} chars)',
    );
    print(
      'Normalized Spoken: "$normalizedSpoken" (${normalizedSpoken.length} chars)',
    );
    print('Distance: $distance, Max Length: $maxLength');

    double accuracy = (1 - distance / maxLength) * 100;
    return accuracy;
  }

  static int _levenshteinDistance(String a, String b) {
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    List<List<int>> matrix = List.generate(
      a.length + 1,
      (i) => List<int>.filled(b.length + 1, 0),
    );

    for (int i = 0; i <= a.length; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= b.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= a.length; i++) {
      for (int j = 1; j <= b.length; j++) {
        int cost = a[i - 1] == b[j - 1] ? 0 : 1;

        matrix[i][j] = [
          matrix[i - 1][j] + 1,
          matrix[i][j - 1] + 1,
          matrix[i - 1][j - 1] + cost,
        ].reduce((min, current) => min < current ? min : current);
      }
    }

    return matrix[a.length][b.length];
  }

  static Map<String, dynamic> calculateDetailedAccuracy(
    String original,
    String spoken,
  ) {
    double accuracy = calculateAccuracy(original, spoken);
    int distance = _levenshteinDistance(
      original.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), ''),
      spoken.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), ''),
    );

    return {
      'accuracy': accuracy,
      'distance': distance,
      'originalLength': original.length,
      'spokenLength': spoken.length,
      'isPassing': accuracy >= 70.0,
    };
  }
}
