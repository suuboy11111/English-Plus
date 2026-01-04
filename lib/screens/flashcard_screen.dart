import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/vocabulary.dart';
import '../services/tts_service.dart';

class FlashcardScreen extends StatefulWidget {
  final List<Vocabulary> vocabularies;

  const FlashcardScreen({
    super.key,
    required this.vocabularies,
  });

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;
  bool isFlipped = false;
  late List<Vocabulary> shuffledVocabularies;
  late AnimationController _flipController;
  Set<String> _learnedWords = {};
  final _ttsService = TTSService();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    shuffledVocabularies = List.from(widget.vocabularies)..shuffle();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _ttsService.initialize();
  }

  @override
  void dispose() {
    _flipController.dispose();
    _ttsService.stop();
    super.dispose();
  }

  Future<void> _speakWord() async {
    setState(() {
      _isSpeaking = true;
    });
    final vocab = shuffledVocabularies[currentIndex];
    await _ttsService.speak(vocab.word);
    await Future.delayed(const Duration(milliseconds: 1500));
    setState(() {
      _isSpeaking = false;
    });
  }

  void _flipCard() {
    if (_flipController.isAnimating) return;
    
    if (isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() {
      isFlipped = !isFlipped;
    });
  }

  void _nextCard() {
    if (currentIndex < shuffledVocabularies.length - 1) {
      setState(() {
        currentIndex++;
        isFlipped = false;
        _flipController.reset();
      });
    }
  }

  void _previousCard() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
        isFlipped = false;
        _flipController.reset();
      });
    }
  }

  void _markAsLearned() {
    setState(() {
      final word = shuffledVocabularies[currentIndex].word;
      if (_learnedWords.contains(word)) {
        _learnedWords.remove(word);
      } else {
        _learnedWords.add(word);
      }
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (details.primaryVelocity == null) return;
    
    if (details.primaryVelocity! < -500) {
      // Swipe left - next
      _nextCard();
    } else if (details.primaryVelocity! > 500) {
      // Swipe right - previous
      _previousCard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final vocab = shuffledVocabularies[currentIndex];
    final isLearned = _learnedWords.contains(vocab.word);
    final progress = (currentIndex + 1) / shuffledVocabularies.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Flashcard (${currentIndex + 1}/${shuffledVocabularies.length})'),
        actions: [
          IconButton(
            icon: Icon(
              isLearned ? Icons.check_circle : Icons.check_circle_outline,
              color: isLearned ? Colors.green : null,
            ),
            onPressed: _markAsLearned,
            tooltip: isLearned ? 'Bỏ đánh dấu đã học' : 'Đánh dấu đã học',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tiến độ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),

            // Flashcard
            Expanded(
              child: GestureDetector(
                onHorizontalDragEnd: _onHorizontalDragEnd,
                onTap: _flipCard,
                child: Center(
                  child: AnimatedBuilder(
                    animation: _flipController,
                    builder: (context, child) {
                      final angle = _flipController.value * 3.14159; // π radians
                      final isFront = _flipController.value < 0.5;
                      
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(angle),
                        child: isFront
                            ? _FlashcardFront(
                                vocab: vocab,
                                colorScheme: colorScheme,
                                theme: theme,
                                onSpeak: _speakWord,
                                isSpeaking: _isSpeaking,
                              )
                            : Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()..rotateY(3.14159),
                                child: _FlashcardBack(
                                  vocab: vocab,
                                  colorScheme: colorScheme,
                                  theme: theme,
                                ),
                              ),
                      );
                    },
                  )
                      .animate()
                      .scale(duration: 200.ms, curve: Curves.easeOut)
                      .fadeIn(duration: 200.ms),
                ),
              ),
            ),

            // Swipe hint
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.swipe_left, size: 16, color: Colors.grey[400]),
                  const SizedBox(width: 8),
                  Text(
                    'Vuốt để chuyển thẻ',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _NavButton(
                    icon: Icons.arrow_back_ios,
                    onPressed: currentIndex > 0 ? _previousCard : null,
                    colorScheme: colorScheme,
                  ),
                  ElevatedButton.icon(
                    onPressed: _flipCard,
                    icon: Icon(isFlipped ? Icons.refresh : Icons.visibility),
                    label: Text(isFlipped ? 'Lật lại' : 'Xem nghĩa'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  _NavButton(
                    icon: Icons.arrow_forward_ios,
                    onPressed: currentIndex < shuffledVocabularies.length - 1
                        ? _nextCard
                        : null,
                    colorScheme: colorScheme,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashcardFront extends StatelessWidget {
  final Vocabulary vocab;
  final ColorScheme colorScheme;
  final ThemeData theme;
  final VoidCallback onSpeak;
  final bool isSpeaking;

  const _FlashcardFront({
    required this.vocab,
    required this.colorScheme,
    required this.theme,
    required this.onSpeak,
    this.isSpeaking = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.55,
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
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              vocab.word,
              style: theme.textTheme.displayLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    vocab.pronunciation,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white.withOpacity(0.95),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: isSpeaking ? null : onSpeak,
                  icon: isSpeaking
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(
                          Icons.volume_up,
                          color: Colors.white,
                          size: 28,
                        ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.touch_app,
                color: Colors.white.withOpacity(0.8),
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Chạm để xem nghĩa',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashcardBack extends StatelessWidget {
  final Vocabulary vocab;
  final ColorScheme colorScheme;
  final ThemeData theme;

  const _FlashcardBack({
    required this.vocab,
    required this.colorScheme,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.secondary,
            colorScheme.secondary.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colorScheme.secondary.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              vocab.meaning,
              style: theme.textTheme.displayMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.format_quote,
                        color: Colors.white.withOpacity(0.9),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ví dụ',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    vocab.example,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vocab.exampleTranslation,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.85),
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                vocab.category,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final ColorScheme colorScheme;

  const _NavButton({
    required this.icon,
    required this.onPressed,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon),
        style: IconButton.styleFrom(
          padding: const EdgeInsets.all(16),
          foregroundColor: onPressed != null
              ? colorScheme.primary
              : Colors.grey[300],
        ),
      ),
    );
  }
}
