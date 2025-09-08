import 'package:aplikasi_bahasa_inggris/models/quiz_models.dart';
import 'package:aplikasi_bahasa_inggris/pages/core/quiz_result.dart';
import 'package:aplikasi_bahasa_inggris/services/quiz_services.dart';
import 'package:aplikasi_bahasa_inggris/services/speech_service.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_appbar.dart';
import 'package:flutter/material.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({Key? key}) : super(key: key);

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late QuizState _quizState;
  final SpeechService _speechService = SpeechService();
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeQuiz();
    _initializeSpeech();
  }

  void _initializeQuiz() {
    final sentences = QuizService.generateRandomQuiz();
    _quizState = QuizState(sentences: sentences, results: [], currentIndex: 0);
  }

  Future<void> _initializeSpeech() async {
    final initialized = await _speechService.initialize();
    setState(() {
      _isInitialized = initialized;
    });

    if (!initialized) {
      _showErrorDialog(
        'Failed to initialize speech recognition. Please check microphone permissions.',
      );
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Error'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  Future<void> _startListening() async {
    if (!_isInitialized) return;

    setState(() {
      _quizState = _quizState.copyWith(
        isListening: true,
        currentSpokenText: '',
      );
    });

    await _speechService.startListening(
      onResult: (spokenText) {
        setState(() {
          _quizState = _quizState.copyWith(currentSpokenText: spokenText);
        });
      },
      onListeningComplete: () {
        setState(() {
          _quizState = _quizState.copyWith(isListening: false);
        });
      },
    );
  }

  Future<void> _stopListening() async {
    await _speechService.stopListening();
    setState(() {
      _quizState = _quizState.copyWith(isListening: false);
    });
  }

  void _nextQuestion() {
    if (_quizState.currentSentence == null) return;

    final currentSentence = _quizState.currentSentence!;

    double accuracy = QuizService.calculateAccuracy(
      currentSentence.text,
      _quizState.currentSpokenText,
    );

    bool isCorrect = accuracy >= 70.0;

    final result = QuizResult(
      sentenceId: currentSentence.id,
      originalText: currentSentence.text,
      spokenText: _quizState.currentSpokenText,
      isCorrect: isCorrect,
      accuracy: accuracy,
    );

    final newResults = List<QuizResult>.from(_quizState.results)..add(result);

    setState(() {
      _quizState = _quizState.copyWith(
        results: newResults,
        currentIndex: _quizState.currentIndex + 1,
        currentSpokenText: '',
      );
    });

    if (_quizState.isCompleted) {
      _navigateToScore();
    }
  }

  void _navigateToScore() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ScoreScreen(quizState: _quizState),
      ),
    );
  }

  @override
  void dispose() {
    _speechService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Pronunciation Quiz'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final currentSentence = _quizState.currentSentence;
    if (currentSentence == null) {
      return const Scaffold(body: Center(child: Text('Quiz completed')));
    }

    return Scaffold(
      appBar: SharedAppbar(title: Text('Quiz')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/pattern_bg.png'),
                  repeat: ImageRepeat.repeat,
                  opacity: 0.5,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value:
                      (_quizState.currentIndex + 1) /
                      _quizState.sentences.length,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
                const SizedBox(height: 20),

                Text(
                  'Question ${_quizState.currentIndex + 1} of ${_quizState.sentences.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),

                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const Text(
                          'Say this sentence:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          currentSentence.text,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 10),
                        Text(
                          currentSentence.translation,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                if (_quizState.isListening)
                  const Card(
                    color: Colors.green,
                    child: Padding(
                      padding: EdgeInsets.all(15.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.mic, color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            'Listening...',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (_quizState.currentSpokenText.isNotEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Column(
                        children: [
                          const Text(
                            'You said:',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _quizState.currentSpokenText,
                            style: const TextStyle(fontSize: 18),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),

                const Spacer(),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            _quizState.isListening
                                ? _stopListening
                                : _startListening,
                        icon: Icon(
                          _quizState.isListening ? Icons.stop : Icons.mic,
                        ),
                        label: Text(
                          _quizState.isListening ? 'Stop' : 'Start Recording',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _quizState.isListening
                                  ? Colors.red
                                  : Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            _quizState.currentSpokenText.isNotEmpty
                                ? _nextQuestion
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        child: Text(
                          _quizState.currentIndex ==
                                  _quizState.sentences.length - 1
                              ? 'Submit'
                              : 'Next',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
