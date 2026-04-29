import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

/// One Server-Sent Event parsed from the wire.
class SseEvent {
  const SseEvent({this.event, required this.data});

  /// Optional event name (`event:` line in SSE). Null when absent —
  /// callers can dispatch on a `type` JSON field instead.
  final String? event;

  /// The accumulated `data:` lines for this event (joined by `\n`).
  final String data;

  /// Convenience: parse [data] as JSON if it looks like a JSON object.
  Map<String, dynamic>? get json {
    final trimmed = data.trim();
    if (trimmed.isEmpty) return null;
    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) return null;
    try {
      final v = jsonDecode(trimmed);
      return v is Map<String, dynamic> ? v : null;
    } catch (_) {
      return null;
    }
  }
}

/// Minimal SSE client over [Dio]. Streams each `data:` event from a
/// long-lived response and closes when the server hangs up.
///
/// Usage:
/// ```dart
/// final stream = SseClient(api).stream(
///   '/v1/taste/chat',
///   data: {'message': 'spicy ramen'},
/// );
/// await for (final event in stream) {
///   final json = event.json;
///   ...
/// }
/// ```
class SseClient {
  SseClient(this._dio);

  final Dio _dio;

  Stream<SseEvent> stream(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    String method = 'POST',
    Map<String, dynamic>? extraHeaders,
  }) async* {
    final response = await _dio.request<ResponseBody>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: Options(
        method: method,
        responseType: ResponseType.stream,
        headers: {
          'Accept': 'text/event-stream',
          'Cache-Control': 'no-cache',
          ...?extraHeaders,
        },
      ),
    );

    final body = response.data;
    if (body == null) return;

    final lines = body.stream
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    String? eventName;
    final dataBuf = <String>[];

    await for (final line in lines) {
      if (line.isEmpty) {
        if (dataBuf.isNotEmpty) {
          yield SseEvent(
            event: eventName,
            data: dataBuf.join('\n'),
          );
          eventName = null;
          dataBuf.clear();
        }
        continue;
      }
      if (line.startsWith(':')) continue; // SSE comment
      if (line.startsWith('event:')) {
        eventName = line.substring(6).trim();
      } else if (line.startsWith('data:')) {
        dataBuf.add(line.substring(5).trimLeft());
      } else if (line.startsWith('retry:') || line.startsWith('id:')) {
        // Ignored — we do not implement reconnection back-off here;
        // the BLoC restarts the request when the user retries.
      }
    }
    if (dataBuf.isNotEmpty) {
      yield SseEvent(event: eventName, data: dataBuf.join('\n'));
    }
  }
}
