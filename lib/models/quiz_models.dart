class QuizSentence {
  final String text;
  final String id;
  final String translation;

  QuizSentence({
    required this.text,
    required this.id,
    required this.translation,
  });
}

class QuizResult {
  final String sentenceId;
  final String originalText;
  final String spokenText;
  final bool isCorrect;
  final double accuracy;

  QuizResult({
    required this.sentenceId,
    required this.originalText,
    required this.spokenText,
    required this.isCorrect,
    required this.accuracy,
  });
}

class QuizState {
  final List<QuizSentence> sentences;
  final List<QuizResult> results;
  final int currentIndex;
  final bool isListening;
  final String currentSpokenText;

  QuizState({
    required this.sentences,
    required this.results,
    required this.currentIndex,
    this.isListening = false,
    this.currentSpokenText = '',
  });

  QuizState copyWith({
    List<QuizSentence>? sentences,
    List<QuizResult>? results,
    int? currentIndex,
    bool? isListening,
    String? currentSpokenText,
  }) {
    return QuizState(
      sentences: sentences ?? this.sentences,
      results: results ?? this.results,
      currentIndex: currentIndex ?? this.currentIndex,
      isListening: isListening ?? this.isListening,
      currentSpokenText: currentSpokenText ?? this.currentSpokenText,
    );
  }

  bool get isCompleted => currentIndex >= sentences.length;
  QuizSentence? get currentSentence =>
      currentIndex < sentences.length ? sentences[currentIndex] : null;
  int get score => results.where((r) => r.isCorrect).length;
}
