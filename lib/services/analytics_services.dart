import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AnalyticsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveEvaluationResult({
    required double finalScore,
    required double grammarScore,
    required double similarityScore,
    required String topic,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('User not logged in');

      final userRef = _firestore.collection('users').doc(userId);
      final analyticsRef = userRef.collection('analytics').doc();

      await _firestore.runTransaction((transaction) async {
        final doc = await transaction.get(userRef);
        final currentPracticeCount = doc.data()?['practiceCount'] ?? 0;
        final currentTotalScore = doc.data()?['totalScore'] ?? 0.0;
        final currentTotalGrammar = doc.data()?['totalGrammar'] ?? 0.0;
        final currentTotalSimilarity = doc.data()?['totalSimilarity'] ?? 0.0;

        transaction.update(userRef, {
          'practiceCount': currentPracticeCount + 1,
          'totalScore': currentTotalScore + finalScore,
          'totalGrammar': currentTotalGrammar + grammarScore,
          'totalSimilarity': currentTotalSimilarity + similarityScore,
          'lastUpdated': FieldValue.serverTimestamp(),
        });

        transaction.set(analyticsRef, {
          'finalScore': finalScore,
          'grammarScore': grammarScore,
          'similarityScore': similarityScore,
          'topic': topic,
          'timestamp': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      print('Error saving evaluation result: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserAnalytics() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) throw Exception('User not logged in');

      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) {
        return {
          'averageScore': 0.0,
          'averageGrammar': 0.0,
          'averageSimilarity': 0.0,
          'practiceCount': 0,
        };
      }

      final data = doc.data()!;
      final practiceCount = data['practiceCount'] ?? 0;

      return {
        'averageScore':
            practiceCount > 0
                ? (data['totalScore'] ?? 0.0) / practiceCount
                : 0.0,
        'averageGrammar':
            practiceCount > 0
                ? (data['totalGrammar'] ?? 0.0) / practiceCount
                : 0.0,
        'averageSimilarity':
            practiceCount > 0
                ? (data['totalSimilarity'] ?? 0.0) / practiceCount
                : 0.0,
        'practiceCount': practiceCount,
      };
    } catch (e) {
      print('Error getting user analytics: $e');
      rethrow;
    }
  }

  Stream<List<Map<String, dynamic>>> getEvaluationHistory() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not logged in');

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('analytics')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
