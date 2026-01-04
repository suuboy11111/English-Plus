import 'package:flutter/material.dart';

class PronunciationService {
  // Simple pronunciation scoring based on word similarity
  // In a production app, you would use a cloud service like Azure Speech Services
  // or Google Cloud Speech-to-Text with pronunciation assessment
  
  static double calculateSimilarity(String expected, String actual) {
    // Convert to lowercase for comparison
    final expectedLower = expected.toLowerCase().trim();
    final actualLower = actual.toLowerCase().trim();

    // Exact match
    if (expectedLower == actualLower) {
      return 1.0;
    }

    // Check if actual contains expected or vice versa (partial match)
    if (actualLower.contains(expectedLower) || expectedLower.contains(actualLower)) {
      return 0.85;
    }

    // Calculate Levenshtein distance
    final distance = _levenshteinDistance(expectedLower, actualLower);
    final maxLength = expectedLower.length > actualLower.length
        ? expectedLower.length
        : actualLower.length;

    if (maxLength == 0) return 1.0;

    // Similarity score (0.0 to 1.0)
    // Use a more forgiving formula for pronunciation
    final similarity = 1.0 - (distance / (maxLength * 1.5));
    return similarity.clamp(0.0, 1.0);
  }

  static int _levenshteinDistance(String s1, String s2) {
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;

    final matrix = List.generate(
      s1.length + 1,
      (i) => List.generate(s2.length + 1, (j) => 0),
    );

    for (int i = 0; i <= s1.length; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= s2.length; j++) {
      matrix[0][j] = j;
    }

    for (int i = 1; i <= s1.length; i++) {
      for (int j = 1; j <= s2.length; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1, // deletion
          matrix[i][j - 1] + 1, // insertion
          matrix[i - 1][j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[s1.length][s2.length];
  }

  static String getScoreFeedback(double score) {
    if (score >= 0.9) {
      return 'Xuất sắc! Phát âm của bạn rất chính xác!';
    } else if (score >= 0.7) {
      return 'Tốt! Phát âm của bạn khá chính xác.';
    } else if (score >= 0.5) {
      return 'Khá tốt! Hãy cố gắng phát âm rõ ràng hơn.';
    } else {
      return 'Cần cải thiện. Hãy nghe lại và thử lại.';
    }
  }

  static Color getScoreColor(double score) {
    if (score >= 0.9) {
      return Colors.green;
    } else if (score >= 0.7) {
      return Colors.blue;
    } else if (score >= 0.5) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }
}
