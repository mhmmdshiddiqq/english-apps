import 'package:aplikasi_bahasa_inggris/pages/core/profile_page.dart';
import 'package:aplikasi_bahasa_inggris/services/analytics_services.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SpeechResultPage extends StatefulWidget {
  final List<Map<String, String>> messages;
  final String topic;

  const SpeechResultPage({
    Key? key,
    required this.messages,
    required this.topic,
  }) : super(key: key);

  @override
  _SpeechResultPageState createState() => _SpeechResultPageState();
}

class _SpeechResultPageState extends State<SpeechResultPage> {
  double similarityScore = 0.0;
  double grammarScore = 0.0;
  double finalScore = 0.0;
  List<dynamic> grammarErrors = [];
  List<dynamic> grammarSuggestions = [];
  List<dynamic> detailedResults = [];
  bool isLoading = true;
  String errorMessage = '';
  late AnalyticsService _analyticsService;

  @override
  void initState() {
    super.initState();
    _analyticsService = AnalyticsService();
    _evaluateSpeech();
  }

  Future<void> _evaluateSpeech() async {
    try {
      if (widget.messages.isEmpty) {
        throw Exception("No conversation data to evaluate");
      }

      final userMessages =
          widget.messages.where((m) => m['role'] == 'user').toList();
      final botMessages =
          widget.messages.where((m) => m['role'] == 'bot').toList();

      if (userMessages.isEmpty || botMessages.isEmpty) {
        throw Exception("Conversation must contain both questions and answers");
      }

      final response = await http.post(
        Uri.parse("http://192.168.1.7:8000/evaluate-conversation"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "messages":
              widget.messages
                  .map(
                    (m) => {"role": m['role'], "message": m['message'] ?? ''},
                  )
                  .toList(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode != 200 || data['success'] != true) {
        throw Exception(data['error'] ?? "Failed to evaluate conversation");
      }

      setState(() {
        similarityScore = data['average_similarity']?.toDouble() ?? 0.0;
        grammarScore = data['average_grammar']?.toDouble() ?? 0.0;
        finalScore = data['final_score']?.toDouble() ?? 0.0;
        detailedResults = List<Map<String, dynamic>>.from(
          data['detailed_results'] ?? [],
        );

        grammarErrors =
            detailedResults
                .expand((result) => result['grammar_errors'] ?? [])
                .toList();

        grammarSuggestions =
            detailedResults
                .map((result) => result['suggestion']?.toString() ?? '')
                .toList();
      });

      await _analyticsService.saveEvaluationResult(
        finalScore: finalScore,
        grammarScore: grammarScore,
        similarityScore: similarityScore,
        topic: widget.topic,
      );
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  Widget _buildScoreSection() {
    return Center(
      child: Column(
        children: [
          Text(
            "${finalScore.toStringAsFixed(1)}%",
            style: TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: _getScoreColor(finalScore),
            ),
          ),
          Text(
            "Your Score",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Chip(
                label: Text("Grammar: ${grammarScore.toStringAsFixed(1)}%"),
                backgroundColor: Colors.green[100],
              ),
              SizedBox(width: 8),
              Chip(
                label: Text(
                  "Similarity: ${similarityScore.toStringAsFixed(1)}%",
                ),
                backgroundColor: Colors.blue[100],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEvaluationDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text(
          'Details Evaluation',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        ...detailedResults.map((result) {
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8),
            elevation: 2,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Question: ${result['question']}",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text("Answer: ${result['user_answer']}"),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(
                        label: Text(
                          "Similarity: ${result['similarity']?.toStringAsFixed(1) ?? '0'}%",
                        ),
                      ),
                      SizedBox(width: 8),
                      Chip(
                        label: Text(
                          "Grammar: ${result['grammar_score']?.toStringAsFixed(1) ?? '0'}%",
                        ),
                      ),
                    ],
                  ),
                  if ((result['grammar_errors'] as List).isNotEmpty) ...[
                    SizedBox(height: 8),
                    Text(
                      'Grammatical Errors:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    ...(result['grammar_errors'] as List).map((error) {
                      return Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text("• $error"),
                      );
                    }).toList(),
                  ],
                  SizedBox(height: 8),
                  Text(
                    'Suggestion:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(result['suggestion'] ?? 'Nothing has been suggested'),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildBottomButtons() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                minimumSize: Size(150, 50),
              ),
              child: HeroIcon(
                HeroIcons.home,
                style: HeroIconStyle.solid,
                size: 25,
              ),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SharedBottomNavigationBar(),
                  ),
                  (route) => false,
                );
              },
            ),
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  barrierDismissible: true,
                  builder:
                      (BuildContext context) => AlertDialog(
                        title: const Text('Do You Want to Practice Again?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ProfilePage(),
                                ),
                                (route) => false,
                              );
                            },
                            child: const Text('No'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => SharedBottomNavigationBar(),
                                ),
                                (route) => false,
                              );
                            },
                            child: const Text('Yes'),
                          ),
                        ],
                      ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                minimumSize: Size(150, 50),
              ),
              child: Text('Next', style: TextStyle(fontSize: 20)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.blue[800],
        title: Text('Speech Result', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          // Background pattern
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/pattern_bg.png'),
                repeat: ImageRepeat.repeat,
                opacity: 0.5,
              ),
            ),
          ),

          // Main scrollable content
          SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: 100, // Space for bottom buttons
            ),
            child:
                isLoading
                    ? Center(child: CircularProgressIndicator())
                    : errorMessage.isNotEmpty
                    ? Center(child: Text(errorMessage))
                    : Column(
                      children: [
                        _buildScoreSection(),
                        _buildEvaluationDetails(),
                        SizedBox(height: 80), // Extra space for buttons
                      ],
                    ),
          ),

          // Bottom navigation buttons
          _buildBottomButtons(),
        ],
      ),
    );
  }
}
