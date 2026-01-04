import '../models/vocabulary.dart';
import '../models/category.dart';
import 'package:flutter/material.dart';

class FirestoreConverter {
  /// Convert Firestore document to Vocabulary model
  static Vocabulary vocabularyFromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    return Vocabulary(
      id: docId,
      word: data['word'] as String? ?? '',
      meaning: data['meaning'] as String? ?? '',
      pronunciation: data['pronunciation'] as String? ?? '',
      example: data['example'] as String? ?? '',
      exampleTranslation: data['exampleTranslation'] as String? ?? '',
      category: data['category'] as String? ?? '',
      difficulty: (data['difficulty'] as num?)?.toInt() ?? 1,
      isLearned: data['isLearned'] as bool? ?? false,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
    );
  }

  /// Convert Vocabulary model to Firestore format
  static Map<String, dynamic> vocabularyToFirestore(Vocabulary vocabulary) {
    return {
      'word': vocabulary.word,
      'meaning': vocabulary.meaning,
      'pronunciation': vocabulary.pronunciation,
      'example': vocabulary.example,
      'exampleTranslation': vocabulary.exampleTranslation,
      'category': vocabulary.category,
      'difficulty': vocabulary.difficulty,
      'isLearned': vocabulary.isLearned,
      'reviewCount': vocabulary.reviewCount,
    };
  }

  /// Convert Firestore document to Category model
  static Category categoryFromFirestore(
    Map<String, dynamic> data,
  ) {
    // Parse color from hex string
    Color color = Colors.blue;
    try {
      final colorHex = data['colorHex'] as String? ?? '#0000FF';
      color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      print('Error parsing color: $e');
    }

    return Category(
      id: data['id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      icon: data['icon'] as String? ?? '📚',
      wordCount: (data['wordCount'] as num?)?.toInt() ?? 0,
      color: color,
    );
  }
}



