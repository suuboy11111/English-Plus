import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _isAvailable = false;
  String _lastWords = '';

  Future<bool> initialize() async {
    // Request microphone permission
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      return false;
    }

    _isAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
        }
      },
      onError: (error) {
        _isListening = false;
      },
    );

    return _isAvailable;
  }

  Future<bool> startListening({
    required Function(String) onResult,
    Function()? onDone,
    Function(String)? onPartialResult,
  }) async {
    if (!_isAvailable) {
      final initialized = await initialize();
      if (!initialized) {
        return false;
      }
    }

    if (_isListening) {
      return false;
    }

    _lastWords = '';
    _isListening = true;

    await _speech.listen(
      onResult: (result) {
        _lastWords = result.recognizedWords;
        
        // Call partial result callback for real-time feedback
        if (!result.finalResult && onPartialResult != null) {
          onPartialResult(result.recognizedWords);
        }
        
        if (result.finalResult) {
          onResult(result.recognizedWords);
          _isListening = false;
          if (onDone != null) {
            onDone();
          }
        }
      },
      listenFor: const Duration(seconds: 8), // Tăng thời gian nghe
      pauseFor: const Duration(seconds: 3), // Tăng thời gian pause
      localeId: "en_US",
      cancelOnError: false, // Không tự động cancel khi có lỗi
      partialResults: true,
    );

    return true;
  }

  Future<void> stopListening() async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
    }
  }

  void cancel() {
    _speech.cancel();
    _isListening = false;
  }

  bool get isListening => _isListening;
  bool get isAvailable => _isAvailable;
  String get lastWords => _lastWords;
}

