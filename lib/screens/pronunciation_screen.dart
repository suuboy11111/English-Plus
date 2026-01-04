import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/vocabulary.dart';
import '../services/tts_service.dart';
import '../services/speech_service.dart';
import '../services/pronunciation_service.dart';

class PronunciationScreen extends StatefulWidget {
  final List<Vocabulary> vocabularies;

  const PronunciationScreen({
    super.key,
    required this.vocabularies,
  });

  @override
  State<PronunciationScreen> createState() => _PronunciationScreenState();
}

class _PronunciationScreenState extends State<PronunciationScreen> {
  final _ttsService = TTSService();
  final _speechService = SpeechService();
  int _currentIndex = 0;
  bool _isListening = false;
  bool _isSpeaking = false;
  String _recognizedText = '';
  double? _pronunciationScore;
  bool _showResult = false;
  late List<Vocabulary> _practiceVocabularies;
  Timer? _listeningTimer;

  @override
  void initState() {
    super.initState();
    _practiceVocabularies = List.from(widget.vocabularies)..shuffle();
    _ttsService.initialize();
    _speechService.initialize();
  }

  @override
  void dispose() {
    _ttsService.stop();
    _speechService.stopListening();
    _listeningTimer?.cancel();
    super.dispose();
  }

  Future<void> _speakWord() async {
    setState(() {
      _isSpeaking = true;
      _showResult = false;
      _pronunciationScore = null;
      _recognizedText = '';
    });

    final vocab = _practiceVocabularies[_currentIndex];
    await _ttsService.speak(vocab.word);

    // Wait for speech to complete
    await Future.delayed(const Duration(milliseconds: 1500));
    setState(() {
      _isSpeaking = false;
    });
  }

  Future<void> _startListening() async {
    if (_isListening) {
      await _stopListening();
      return;
    }

    setState(() {
      _isListening = true;
      _recognizedText = '';
      _showResult = false;
      _pronunciationScore = null;
    });

    // Tự động dừng sau 8 giây nếu không có input
    _listeningTimer?.cancel();
    _listeningTimer = Timer(const Duration(seconds: 8), () {
      if (_isListening && mounted) {
        _stopListening();
        if (_recognizedText.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Không nhận diện được giọng nói. Vui lòng thử lại.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          _evaluatePronunciation();
        }
      }
    });

    final vocab = _practiceVocabularies[_currentIndex];
    final success = await _speechService.startListening(
      onResult: (text) {
        setState(() {
          _recognizedText = text;
        });
        // Hủy timer nếu có kết quả
        _listeningTimer?.cancel();
        // Tự động đánh giá sau 1 giây không có input mới
        _listeningTimer = Timer(const Duration(seconds: 1), () {
          if (_isListening && mounted) {
            _stopListening();
            _evaluatePronunciation();
          }
        });
      },
      onPartialResult: (text) {
        // Hiển thị partial results real-time
        setState(() {
          _recognizedText = text;
        });
      },
      onDone: () {
        _listeningTimer?.cancel();
        _evaluatePronunciation();
      },
    );

    if (!success) {
      _listeningTimer?.cancel();
      setState(() {
        _isListening = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Không thể truy cập microphone. Vui lòng cấp quyền.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _stopListening() async {
    _listeningTimer?.cancel();
    await _speechService.stopListening();
    setState(() {
      _isListening = false;
    });
  }

  void _evaluatePronunciation() {
    _listeningTimer?.cancel();
    final vocab = _practiceVocabularies[_currentIndex];
    
    // Nếu không có text được nhận diện, vẫn đánh giá với điểm 0
    final textToEvaluate = _recognizedText.trim().isEmpty 
        ? '' 
        : _recognizedText.trim();
    
    final score = PronunciationService.calculateSimilarity(
      vocab.word,
      textToEvaluate,
    );

    setState(() {
      _isListening = false;
      _pronunciationScore = score;
      _showResult = true;
    });
  }

  void _nextWord() {
    if (_currentIndex < _practiceVocabularies.length - 1) {
      setState(() {
        _currentIndex++;
        _recognizedText = '';
        _pronunciationScore = null;
        _showResult = false;
      });
    } else {
      _showCompletionDialog();
    }
  }

  void _previousWord() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _recognizedText = '';
        _pronunciationScore = null;
        _showResult = false;
      });
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Hoàn thành!'),
        content: const Text('Bạn đã luyện phát âm tất cả các từ.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Về trang chủ'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _currentIndex = 0;
                _recognizedText = '';
                _pronunciationScore = null;
                _showResult = false;
                _practiceVocabularies.shuffle();
              });
            },
            child: const Text('Làm lại'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final vocab = _practiceVocabularies[_currentIndex];
    final progress = (_currentIndex + 1) / _practiceVocabularies.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Luyện phát âm (${_currentIndex + 1}/${_practiceVocabularies.length})',
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress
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

            // Main content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Word card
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
                          Text(
                            vocab.word,
                            style: theme.textTheme.displayLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.volume_up,
                                color: Colors.white.withOpacity(0.9),
                                size: 20,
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
                          const SizedBox(height: 16),
                          Text(
                            vocab.meaning,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .scale(duration: 300.ms, delay: 100.ms)
                        .fadeIn(duration: 300.ms),
                    const SizedBox(height: 32),

                    // Listen button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSpeaking ? null : _speakWord,
                        icon: _isSpeaking
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Icon(Icons.volume_up),
                        label: Text(_isSpeaking ? 'Đang phát...' : 'Nghe phát âm'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Practice section
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.grey[200]!,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Luyện phát âm',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Record button
                          GestureDetector(
                            onTap: _startListening,
                            child: _PulsingMicButton(
                              isListening: _isListening,
                              colorScheme: colorScheme,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isListening
                                ? 'Đang nghe... Hãy nói từ trên'
                                : 'Nhấn để bắt đầu ghi âm',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (_recognizedText.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colorScheme.primary.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.record_voice_over,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      _recognizedText,
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Result
                    if (_showResult && _pronunciationScore != null) ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: PronunciationService.getScoreColor(_pronunciationScore!)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: PronunciationService.getScoreColor(_pronunciationScore!)
                                .withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: PronunciationService.getScoreColor(_pronunciationScore!),
                              ),
                              child: Center(
                                child: Text(
                                  '${(_pronunciationScore! * 100).toInt()}%',
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              PronunciationService.getScoreFeedback(_pronunciationScore!),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: PronunciationService.getScoreColor(_pronunciationScore!),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .scale(duration: 300.ms)
                          .fadeIn(duration: 300.ms),
                    ],

                    // Navigation buttons
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        IconButton(
                          onPressed: _currentIndex > 0 ? _previousWord : null,
                          icon: const Icon(Icons.arrow_back_ios),
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.surface,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _showResult ? _nextWord : null,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              _currentIndex < _practiceVocabularies.length - 1
                                  ? 'Từ tiếp theo'
                                  : 'Hoàn thành',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _currentIndex < _practiceVocabularies.length - 1
                              ? _nextWord
                              : null,
                          icon: const Icon(Icons.arrow_forward_ios),
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.surface,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ],
                    ),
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

class _PulsingMicButton extends StatefulWidget {
  final bool isListening;
  final ColorScheme colorScheme;

  const _PulsingMicButton({
    required this.isListening,
    required this.colorScheme,
  });

  @override
  State<_PulsingMicButton> createState() => _PulsingMicButtonState();
}

class _PulsingMicButtonState extends State<_PulsingMicButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void didUpdateWidget(_PulsingMicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening && !oldWidget.isListening) {
      _controller.repeat(reverse: true);
    } else if (!widget.isListening && oldWidget.isListening) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isListening ? _scaleAnimation.value : 1.0,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: widget.isListening
                    ? [
                        Colors.red,
                        Colors.red.shade400,
                      ]
                    : [
                        widget.colorScheme.secondary,
                        widget.colorScheme.secondary.withOpacity(0.7),
                      ],
              ),
              boxShadow: [
                BoxShadow(
                  color: (widget.isListening
                          ? Colors.red
                          : widget.colorScheme.secondary)
                      .withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              widget.isListening ? Icons.mic : Icons.mic_none,
              size: 50,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }
}

