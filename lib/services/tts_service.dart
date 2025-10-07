import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  bool _ttsEnabled = true;

  bool get ttsEnabled => _ttsEnabled;

  Future<void> initialize() async {
    try {
      // Configurar TTS
      await _flutterTts.setLanguage("es-ES");
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      
      _isInitialized = true;
      debugPrint('TTS Service initialized successfully');
    } catch (e) {
      debugPrint('Error initializing TTS: $e');
      _isInitialized = false;
    }
  }

  Future<void> speak(String text, {bool force = false}) async {
    if (!_ttsEnabled && !force) return;
    if (!_isInitialized) await initialize();
    
    try {
      if (text.isNotEmpty) {
        await _flutterTts.speak(text);
        debugPrint('TTS: $text');
      }
    } catch (e) {
      debugPrint('Error speaking text: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      debugPrint('Error stopping TTS: $e');
    }
  }

  void setTtsEnabled(bool enabled) {
    _ttsEnabled = enabled;
  }

  void dispose() {
    stop();
  }
}