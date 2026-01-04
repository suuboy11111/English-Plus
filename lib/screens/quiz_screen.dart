import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';
import '../models/vocabulary.dart';
import '../services/tts_service.dart';

class QuizScreen extends StatefulWidget {
  final List<Vocabulary> vocabularies;

  const QuizScreen({
    super.key,
    required this.vocabularies,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  int score = 0;
  int? selectedAnswer;
  bool showResult = false;
  late List<Vocabulary> quizVocabularies;
  late List<List<String>> options;
  late AnimationController _animationController;
  final _ttsService = TTSService();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    quizVocabularies = List.from(widget.vocabularies)..shuffle();
    _generateOptions();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _ttsService.initialize();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _speakWord() async {
    setState(() {
      _isSpeaking = true;
    });
    final vocab = quizVocabularies[currentIndex];
    await _ttsService.speak(vocab.word);
    await Future.delayed(const Duration(milliseconds: 1500));
    setState(() {
      _isSpeaking = false;
    });
  }

  void _generateOptions() {
    options = [];
    for (var vocab in quizVocabularies) {
      var wrongAnswers = widget.vocabularies
          .where((v) => v.id != vocab.id)
          .map((v) => v.meaning)
          .toList()
        ..shuffle();
      var optionList = [
        vocab.meaning,
        wrongAnswers[0],
        wrongAnswers[1],
        wrongAnswers[2],
      ]..shuffle();
      options.add(optionList);
    }
  }

  void _selectAnswer(int index) {
    if (showResult) return;

    setState(() {
      selectedAnswer = index;
      showResult = true;
      if (options[currentIndex][index] == quizVocabularies[currentIndex].meaning) {
        score++;
      }
    });
    _animationController.forward();
  }

  void _nextQuestion() {
    if (currentIndex < quizVocabularies.length - 1) {
      setState(() {
        currentIndex++;
        selectedAnswer = null;
        showResult = false;
      });
      _animationController.reset();
    } else {
      _showFinalScore();
    }
  }

  void _showFinalScore() {
    final percentage = (score / quizVocabularies.length) * 100;
    final isExcellent = percentage >= 80;
    final isGood = percentage >= 60;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: isExcellent
                  ? [Colors.green, Colors.green.shade400]
                  : isGood
                      ? [Colors.orange, Colors.orange.shade400]
                      : [Colors.red, Colors.red.shade400],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isExcellent
                    ? Icons.emoji_events
                    : isGood
                        ? Icons.thumb_up
                        : Icons.sentiment_dissatisfied,
                size: 80,
                color: Colors.white,
              ),
              const SizedBox(height: 24),
              Text(
                isExcellent
                    ? 'Xuất sắc!'
                    : isGood
                        ? 'Tốt lắm!'
                        : 'Cố gắng thêm!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Điểm số của bạn',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '$score / ${quizVocabularies.length}',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '${percentage.toInt()}%',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: Colors.white, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Về trang chủ',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() {
                          currentIndex = 0;
                          score = 0;
                          selectedAnswer = null;
                          showResult = false;
                          quizVocabularies.shuffle();
                          _generateOptions();
                          _animationController.reset();
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: Colors.white,
                        foregroundColor: isExcellent
                            ? Colors.green
                            : isGood
                                ? Colors.orange
                                : Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Làm lại',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final vocab = quizVocabularies[currentIndex];
    final currentOptions = options[currentIndex];
    final correctAnswer = vocab.meaning;
    final progress = (currentIndex + 1) / quizVocabularies.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz (${currentIndex + 1}/${quizVocabularies.length})'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Điểm',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$score',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Câu hỏi',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${currentIndex + 1} / ${quizVocabularies.length}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                    ),
                  ),
                ],
              ),
            ),

            // Question
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Question card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary,
                            colorScheme.primary.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withOpacity(0.3),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Câu ${currentIndex + 1}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            vocab.word,
                            style: theme.textTheme.displayMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                icon: _isSpeaking
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : const Icon(
                                        Icons.volume_up,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                onPressed: _isSpeaking ? null : _speakWord,
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                vocab.pronunciation,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white.withOpacity(0.9),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .scale(duration: 300.ms, delay: 100.ms)
                        .fadeIn(duration: 300.ms),
                    const SizedBox(height: 32),
                    Text(
                      'Nghĩa của từ này là gì?',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Answer options
                    ...List.generate(
                      currentOptions.length,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _AnswerButton(
                          text: currentOptions[index],
                          index: index,
                          isSelected: selectedAnswer == index,
                          isCorrect: currentOptions[index] == correctAnswer,
                          showResult: showResult,
                          onTap: () => _selectAnswer(index),
                        )
                            .animate()
                            .fadeIn(
                              duration: 300.ms,
                              delay: (index * 100).ms,
                            )
                            .slideX(
                              begin: 0.1,
                              duration: 300.ms,
                              delay: (index * 100).ms,
                            ),
                      ),
                    ),

                    // Next button
                    if (showResult) ...[
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _nextQuestion,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            currentIndex < quizVocabularies.length - 1
                                ? 'Câu tiếp theo'
                                : 'Xem kết quả',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      )
                          .animate()
                          .scale(duration: 200.ms)
                          .fadeIn(duration: 200.ms),
                    ],
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  final String text;
  final int index;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final VoidCallback onTap;

  const _AnswerButton({
    required this.text,
    required this.index,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color? backgroundColor;
    Color? textColor;
    Color? borderColor;
    IconData? icon;

    if (showResult) {
      if (isCorrect) {
        backgroundColor = Colors.green.withOpacity(0.1);
        textColor = Colors.green.shade700;
        borderColor = Colors.green;
        icon = Icons.check_circle;
      } else if (isSelected && !isCorrect) {
        backgroundColor = Colors.red.withOpacity(0.1);
        textColor = Colors.red.shade700;
        borderColor = Colors.red;
        icon = Icons.cancel;
      } else {
        backgroundColor = Colors.grey[100];
        textColor = Colors.grey[700];
        borderColor = Colors.grey[300];
      }
    } else {
      backgroundColor = isSelected
          ? theme.colorScheme.primary.withOpacity(0.1)
          : Colors.grey[50];
      textColor = isSelected
          ? theme.colorScheme.primary
          : Colors.black87;
      borderColor = isSelected
          ? theme.colorScheme.primary
          : Colors.grey[300]!;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor!,
            width: 2,
          ),
          boxShadow: showResult && (isCorrect || (isSelected && !isCorrect))
              ? [
                  BoxShadow(
                    color: borderColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            // Option letter
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: borderColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index), // A, B, C, D
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Answer text
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: textColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            // Icon
            if (icon != null)
              Icon(
                icon,
                color: textColor,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }
}
