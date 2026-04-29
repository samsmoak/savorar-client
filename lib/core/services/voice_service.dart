import 'dart:async';
import 'dart:developer' as developer;

import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Wraps `speech_to_text` so the rest of the app talks to a small
/// stream-shaped API. Used by Savor-AI A4 (Voice Mode) and the chat
/// composer's mic button.
///
/// Lifecycle:
///  - Construct once (DI singleton) and call [initialize] at app start.
///  - Call [start] to begin a session — emits partials on [transcripts]
///    and amplitude updates on [amplitudes]. Closes [done] when the
///    final result lands.
///  - Call [stop] from UI controls (the spec's stop button).
///  - The service tolerates permission denial and missing recognizers;
///    consumers see [done.add('')] in that case.
class VoiceService {
  VoiceService();

  final SpeechToText _stt = SpeechToText();
  bool _initialized = false;
  bool _initializing = false;

  final _transcripts = StreamController<String>.broadcast();
  final _amplitudes = StreamController<double>.broadcast();
  final _done = StreamController<String>.broadcast();

  Stream<String> get transcripts => _transcripts.stream;
  Stream<double> get amplitudes => _amplitudes.stream;
  Stream<String> get done => _done.stream;

  bool get isListening => _stt.isListening;

  Future<bool> initialize() async {
    if (_initialized || _initializing) return _initialized;
    _initializing = true;
    try {
      final mic = await Permission.microphone.request();
      if (!mic.isGranted) return _initialized = false;
      _initialized = await _stt.initialize(
        onError: (e) =>
            developer.log('[VoiceService] error: ${e.errorMsg}', name: 'voice'),
        onStatus: (s) =>
            developer.log('[VoiceService] status: $s', name: 'voice'),
      );
    } catch (e, st) {
      developer.log('[VoiceService] init failed',
          error: e, stackTrace: st, name: 'voice');
      _initialized = false;
    } finally {
      _initializing = false;
    }
    return _initialized;
  }

  Future<void> start({String localeId = 'en_US'}) async {
    final ok = await initialize();
    if (!ok) {
      _done.add('');
      return;
    }
    await _stt.listen(
      localeId: localeId,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
      onResult: _onResult,
      onSoundLevelChange: (level) {
        // Map dB-ish level (-2..10) to 0..1.
        final norm = ((level + 2) / 12).clamp(0.0, 1.0);
        _amplitudes.add(norm);
      },
    );
  }

  Future<void> stop() async {
    if (!_initialized) {
      _done.add('');
      return;
    }
    await _stt.stop();
  }

  Future<void> cancel() async {
    if (!_initialized) return;
    await _stt.cancel();
  }

  void _onResult(SpeechRecognitionResult r) {
    _transcripts.add(r.recognizedWords);
    if (r.finalResult) {
      _done.add(r.recognizedWords);
    }
  }

  Future<void> dispose() async {
    await _transcripts.close();
    await _amplitudes.close();
    await _done.close();
  }
}
