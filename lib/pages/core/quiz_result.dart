import 'package:aplikasi_bahasa_inggris/models/quiz_models.dart';
import 'package:aplikasi_bahasa_inggris/pages/core/quiz_page.dart';
import 'package:aplikasi_bahasa_inggris/services/quiz_services.dart';
import 'package:flutter/material.dart';

class ScoreScreen extends StatelessWidget {
  final QuizState quizState;

  const ScoreScreen({Key? key, required this.quizState}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final score = quizState.score;
    final totalQuestions = quizState.sentences.length;
    final percentage = (score / totalQuestions * 100).round();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.blue[800],
        title: Text('Quiz Result', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
      ),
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
                Card(
                  elevation: 6,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Icon(
                          percentage >= 70
                              ? Icons.emoji_events
                              : percentage >= 50
                              ? Icons.sentiment_satisfied
                              : Icons.sentiment_dissatisfied,
                          size: 50,
                          color:
                              percentage >= 70
                                  ? Colors.amber
                                  : percentage >= 50
                                  ? Colors.green
                                  : Colors.orange,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'Nilai Akhir',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '$score / $totalQuestions',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                        Text(
                          '$percentage%',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color:
                                percentage >= 70
                                    ? Colors.green
                                    : percentage >= 50
                                    ? Colors.blue
                                    : Colors.orange,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          percentage >= 70
                              ? 'Excellent!'
                              : percentage >= 50
                              ? 'Good Job!'
                              : 'Keep Practicing!',
                          style: TextStyle(
                            fontSize: 16,
                            color:
                                percentage >= 70
                                    ? Colors.green
                                    : percentage >= 50
                                    ? Colors.blue
                                    : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TabBar(
                          indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          labelColor: Colors.black,
                          unselectedLabelColor: Colors.grey[700],
                          tabs: const [
                            Tab(text: 'Ringkasan'),
                            Tab(text: 'Detail'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.45,
                        child: TabBarView(
                          children: [
                            _buildSummaryTab(context),

                            _buildDetailTab(context),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => const QuizScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.refresh, size: 20),
                        label: const Text('Coba Lagi'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).popUntil((route) => route.isFirst);
                        },
                        icon: const Icon(Icons.home, size: 20),
                        label: const Text('Beranda'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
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

  Widget _buildSummaryTab(BuildContext context) {
    final correctCount = quizState.score;
    final totalCount = quizState.sentences.length;
    final incorrectCount = totalCount - correctCount;

    return SingleChildScrollView(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCard('Benar', '$correctCount', Colors.green),
              _buildStatCard('Salah', '$incorrectCount', Colors.red),
              _buildStatCard('Total', '$totalCount', Colors.blue),
            ],
          ),
          const SizedBox(height: 20),

          const Text(
            'Distribusi Akurasi:',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ..._buildAccuracyDistribution(),
        ],
      ),
    );
  }

  Widget _buildDetailTab(BuildContext context) {
    return ListView.builder(
      itemCount: quizState.results.length,
      itemBuilder: (context, index) {
        final result = quizState.results[index];
        final originalSentence = quizState.sentences.firstWhere(
          (s) => s.id == result.sentenceId,
          orElse: () => QuizSentence(text: '', translation: '', id: ''),
        );

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      result.isCorrect ? Icons.check_circle : Icons.cancel,
                      color: result.isCorrect ? Colors.green : Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Soal ${index + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            result.isCorrect
                                ? Colors.green[50]
                                : Colors.red[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: result.isCorrect ? Colors.green : Colors.red,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${result.accuracy.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color:
                              result.isCorrect
                                  ? Colors.green[800]
                                  : Colors.red[800],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                Text(
                  'Teks: ${result.originalText}',
                  style: const TextStyle(fontSize: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                Text(
                  'Jawaban: ${result.spokenText.isNotEmpty ? result.spokenText : "Tidak terdeteksi"}',
                  style: TextStyle(
                    fontSize: 14,
                    color:
                        result.isCorrect ? Colors.green[700] : Colors.red[700],
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                if (result.spokenText.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: result.accuracy / 100,
                        backgroundColor: Colors.grey[300],
                        color: result.isCorrect ? Colors.green : Colors.red,
                        minHeight: 6,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  List<Widget> _buildAccuracyDistribution() {
    Map<String, int> distribution = {
      '90-100%': 0,
      '80-89%': 0,
      '70-79%': 0,
      '60-69%': 0,
      '0-59%': 0,
    };

    for (var result in quizState.results) {
      double accuracy = result.accuracy;
      if (accuracy >= 90) {
        distribution['90-100%'] = distribution['90-100%']! + 1;
      } else if (accuracy >= 80) {
        distribution['80-89%'] = distribution['80-89%']! + 1;
      } else if (accuracy >= 70) {
        distribution['70-79%'] = distribution['70-79%']! + 1;
      } else if (accuracy >= 60) {
        distribution['60-69%'] = distribution['60-69%']! + 1;
      } else {
        distribution['0-59%'] = distribution['0-59%']! + 1;
      }
    }

    return distribution.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              child: Text(entry.key, style: const TextStyle(fontSize: 12)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LinearProgressIndicator(
                value: entry.value / quizState.results.length,
                backgroundColor: Colors.grey[300],
                color: _getColorForRange(entry.key),
                minHeight: 8,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${entry.value}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }).toList();
  }

  Color _getColorForRange(String range) {
    switch (range) {
      case '90-100%':
        return Colors.green;
      case '80-89%':
        return Colors.lightGreen;
      case '70-79%':
        return Colors.blue;
      case '60-69%':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }
}
