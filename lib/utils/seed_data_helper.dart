import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/vocabulary.dart';
import '../data/categories_data.dart';
import '../data/vocabularies_seed_data.dart';

class SeedDataHelper {
  /// Convert Category model to Firestore format
  static Map<String, dynamic> categoryToFirestore(Category category) {
    return {
      'id': category.id,
      'name': category.name,
      'icon': category.icon,
      'wordCount': category.wordCount,
      'colorHex': _colorToHex(category.color),
    };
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

  /// Convert Color to hex string
  static String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2, 8).toUpperCase()}';
  }

  /// Get all categories in Firestore format
  static List<Map<String, dynamic>> getAllCategoriesForFirestore() {
    return CategoriesData.getAllCategories()
        .map((category) => categoryToFirestore(category))
        .toList();
  }

  /// Get all vocabularies in Firestore format
  static List<Map<String, dynamic>> getAllVocabulariesForFirestore() {
    return VocabulariesSeedData.getAllVocabularies()
        .map((vocab) => vocabularyToFirestore(vocab))
        .toList();
  }
}



