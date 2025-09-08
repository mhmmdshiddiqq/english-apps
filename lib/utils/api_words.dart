import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

Future<Word> fetchWord() async {
  final apiKey = '';
  final url = Uri.parse(
    'https://api.wordnik.com/v4/words.json/wordOfTheDay?api_key=$apiKey',
  );
  try {
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);
      return Word.fromJson(jsonData);
    } else {
      throw Exception('Failed to load word');
    }
  } catch (e) {
    throw Exception('Error fetching word: $e');
  }
}

String capitalize(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

class Word {
  final String words;
  final String texts;
  final String partOfSpeech;

  const Word({
    required this.words,
    required this.texts,
    required this.partOfSpeech,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    final definitions = json['definitions'] as List<dynamic>?;
    final textDefinition =
        definitions != null && definitions.isNotEmpty
            ? definitions[0] as Map<String, dynamic>?
            : null;

    return Word(
      words: capitalize(json['word'] ?? 'Unknown'),
      texts: textDefinition?['text'] ?? 'No definition available',
      partOfSpeech: textDefinition?['partOfSpeech'] ?? 'Unknown',
    );
  }
}
