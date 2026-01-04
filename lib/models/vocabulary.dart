class Vocabulary {
  final String id;
  final String word;
  final String meaning;
  final String pronunciation;
  final String example;
  final String exampleTranslation;
  final String category;
  final int difficulty; // 1-5
  final bool isLearned;
  final int reviewCount;

  Vocabulary({
    required this.id,
    required this.word,
    required this.meaning,
    required this.pronunciation,
    required this.example,
    required this.exampleTranslation,
    required this.category,
    this.difficulty = 1,
    this.isLearned = false,
    this.reviewCount = 0,
  });

  Vocabulary copyWith({
    String? id,
    String? word,
    String? meaning,
    String? pronunciation,
    String? example,
    String? exampleTranslation,
    String? category,
    int? difficulty,
    bool? isLearned,
    int? reviewCount,
  }) {
    return Vocabulary(
      id: id ?? this.id,
      word: word ?? this.word,
      meaning: meaning ?? this.meaning,
      pronunciation: pronunciation ?? this.pronunciation,
      example: example ?? this.example,
      exampleTranslation: exampleTranslation ?? this.exampleTranslation,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      isLearned: isLearned ?? this.isLearned,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }
}







