import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../config/app_config.dart';

/// WebSocket helper with exponential reconnect (1s → 30s, 1.5×). The server
/// pings every 20s with a 5s timeout — `web_socket_channel` handles pong
/// frames automatically (spec A.6), so no app-side heartbeat is needed.
///
/// [connect] returns a broadcast stream of decoded JSON envelopes:
///   `{ "type": "...", "order": {...}, "ts": <ms> }`
class WebSocketClient {
  WebSocketClient();

  Stream<Map<String, dynamic>> connect(
    String path, {
    String? token,
    Duration initialDelay = const Duration(seconds: 1),
    Duration maxDelay = const Duration(seconds: 30),
    int maxAttempts = 0, // 0 = retry forever
  }) {
    final controller = StreamController<Map<String, dynamic>>.broadcast();
    final state = _ConnectionState(
      uri: _buildUri(path, token),
      initialDelay: initialDelay,
      maxDelay: maxDelay,
      maxAttempts: maxAttempts,
      controller: controller,
    );

    controller.onCancel = state.dispose;
    scheduleMicrotask(state.open);

    return controller.stream;
  }

  Uri _buildUri(String path, String? token) {
    final base = AppConfig.wsBaseUrl;
    final query = (token != null && token.isNotEmpty) ? '?token=$token' : '';
    return Uri.parse('$base$path$query');
  }
}

class _ConnectionState {
  _ConnectionState({
    required this.uri,
    required this.initialDelay,
    required this.maxDelay,
    required this.maxAttempts,
    required this.controller,
  }) : _delay = initialDelay;

  final Uri uri;
  final Duration initialDelay;
  final Duration maxDelay;
  final int maxAttempts;
  final StreamController<Map<String, dynamic>> controller;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Duration _delay;
  int _attempts = 0;
  bool _closed = false;

  void open() {
    if (_closed) return;
    try {
      final channel = WebSocketChannel.connect(uri);
      _channel = channel;
      _attempts = 0;
      _delay = initialDelay;
      _subscription = channel.stream.listen(
        _onData,
        onError: (Object _) => _scheduleReconnect(),
        onDone: _scheduleReconnect,
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _onData(dynamic data) {
    if (data is! String) return;
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map<String, dynamic>) {
        controller.add(decoded);
      }
    } catch (_) {
      // Malformed frame — server contract says JSON. Drop silently.
    }
  }

  void _scheduleReconnect() {
    if (_closed) return;
    _attempts += 1;
    if (maxAttempts > 0 && _attempts > maxAttempts) {
      unawaited(controller.close());
      return;
    }
    final wait = _delay;
    _delay = Duration(
      milliseconds: (_delay.inMilliseconds * 1.5)
          .clamp(0, maxDelay.inMilliseconds)
          .toInt(),
    );
    Future<void>.delayed(wait, open);
  }

  Future<void> dispose() async {
    _closed = true;
    await _subscription?.cancel();
    await _channel?.sink.close();
  }
}
