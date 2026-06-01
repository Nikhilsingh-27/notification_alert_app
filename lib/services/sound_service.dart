import 'package:flutter/foundation.dart';

/// A stub SoundService for the static UI demo.
/// All methods are no-ops that just print debug messages.
/// Real audio/TTS integration will be added when the backend is connected.
class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  /// Speaks the given text using Text-to-Speech (TTS)
  void speak(String text) {
    debugPrint('[SoundService] TTS: $text');
  }

  /// Stop any ongoing speech
  void stopSpeech() {
    debugPrint('[SoundService] TTS stopped');
  }

  /// Plays a synthesized alert chime or sound preview
  void playSound(String soundName) {
    debugPrint('[SoundService] Playing sound: $soundName');
  }
}
