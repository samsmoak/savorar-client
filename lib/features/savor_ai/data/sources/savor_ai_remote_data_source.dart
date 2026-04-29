import 'dart:async';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/sse_client.dart';
import '../models/ai_chat_message.dart';
import '../models/craving.dart';
import '../models/dish_match.dart';
import '../models/flavor_profile.dart';
import '../models/taste_profile.dart';

/// Backend contract endpoints for Savor-AI. See `BACKEND_REQUIREMENTS.md`
/// for request/response shape and the SSE event stream protocol.
class SavorAiRemoteDataSource {
  SavorAiRemoteDataSource(this._api) : _sse = SseClient(_api.raw);

  final ApiClient _api;
  final SseClient _sse;

  /// `POST /api/ai/chat` — server streams `clarify`, `step`,
  /// `answer`, `followups` events for a single user prompt.
  Stream<Map<String, dynamic>> streamChat({
    String? conversationId,
    required String message,
    bool voice = false,
    double? lat,
    double? lng,
  }) async* {
    final body = <String, dynamic>{
      'message': message,
      'voice': voice,
      if (conversationId != null) 'conversation_id': conversationId,
      if (lat != null && lng != null)
        'location': {'lat': lat, 'lng': lng},
    };
    final stream = _sse.stream('/api/ai/chat', data: body);
    await for (final ev in stream) {
      final json = ev.json;
      if (json != null) yield json;
    }
  }

  Future<TasteProfile> getTasteProfile() async {
    final r = await _api.get<Map<String, dynamic>>('/api/me/taste-profile');
    return TasteProfile.fromJson(r.data ?? const {});
  }

  Future<TasteProfile> putTasteProfile(TasteProfile p) async {
    final r = await _api.put<Map<String, dynamic>>(
      '/api/me/taste-profile',
      data: p.toJson(),
    );
    return TasteProfile.fromJson(r.data ?? const {});
  }

  Future<List<DishMatch>> recommend({
    required Map<String, dynamic> tasteFingerprint,
    double? lat,
    double? lng,
  }) async {
    final r = await _api.post<Map<String, dynamic>>(
      '/api/ai/recommend',
      data: {
        'taste': tasteFingerprint,
        if (lat != null && lng != null)
          'location': {'lat': lat, 'lng': lng},
      },
    );
    final dishes = (r.data?['dishes'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(DishMatch.fromJson)
        .toList(growable: false);
    return dishes;
  }

  Future<List<DishMatch>> search({
    required String query,
    Map<String, String> filters = const {},
  }) async {
    final r = await _api.get<Map<String, dynamic>>(
      '/api/ai/search',
      queryParameters: {'q': query, ...filters},
    );
    final dishes = (r.data?['dishes'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(DishMatch.fromJson)
        .toList(growable: false);
    return dishes;
  }

  Future<DishMatch> dish(String id) async {
    final r = await _api.get<Map<String, dynamic>>('/api/ai/dishes/$id');
    return DishMatch.fromJson(r.data ?? const {});
  }

  Future<List<Craving>> listCravings() async {
    final r = await _api.get<Map<String, dynamic>>('/api/ai/cravings');
    final list = (r.data?['cravings'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    return list
        .map((m) => Craving(
              id: m['id'] as String? ?? '',
              title: m['title'] as String? ?? '',
              summary: m['summary'] as String? ?? '',
              emoji: m['emoji'] as String? ?? '🍽',
              dateLabel: m['date_label'] as String? ?? '',
              matchPct: (m['match'] as num?)?.toInt(),
              pinned: m['pinned'] as bool? ?? false,
            ))
        .toList(growable: false);
  }

  Future<void> pinCraving(String id, {bool pinned = true}) async {
    if (pinned) {
      await _api.put<Map<String, dynamic>>('/api/ai/cravings/$id/pin');
    } else {
      await _api.delete<Map<String, dynamic>>('/api/ai/cravings/$id/pin');
    }
  }

  Future<void> deleteCraving(String id) async {
    await _api.delete<Map<String, dynamic>>('/api/ai/cravings/$id');
  }

  /// Build an [AiChatMessage] from a `clarify` event payload. Kept on
  /// the data source so the repository (and UI) only ever see typed
  /// messages, never raw JSON.
  static AiChatMessage clarifyMessage(Map<String, dynamic> json) {
    final taste = json['taste'] as Map<String, dynamic>? ?? const {};
    final suggestions = (json['suggestions'] as List? ?? const [])
        .whereType<String>()
        .toList(growable: false);
    return AiChatMessage(
      role: AiRole.assistant,
      content: 'Got it. Quick check — where are you on these?',
      suggestions: suggestions,
      // Encode taste sliders into the message via a small JSON map carried
      // alongside the visible content. The message bubble looks for a
      // header phrase to render the sliders inline today; once the bloc
      // grows a `clarification` field this raw JSON moves there.
      sources: [
        AiSource(kind: 'taste', name: _formatTaste(taste)),
      ],
    );
  }

  static AiChatMessage answerMessage(Map<String, dynamic> json) {
    final sources = (json['sources'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((m) => AiSource(
              kind: m['kind'] as String? ?? 'menu',
              name: m['name'] as String? ?? '',
            ))
        .toList(growable: false);
    final dishes = (json['dishes'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(DishMatch.fromJson)
        .toList(growable: false);
    return AiChatMessage(
      role: AiRole.assistant,
      content: json['text'] as String? ?? '',
      sources: sources,
      matchCount: dishes.length,
    );
  }

  /// Step events translate to a [RetrievalStep]. The bloc owns the
  /// running list and rebuilds the AI bubble on each update.
  static RetrievalStep retrievalStep(Map<String, dynamic> json) {
    final id = json['step'] as String? ?? '';
    final status = (json['status'] as String? ?? 'pending');
    return RetrievalStep(
      id: id,
      label: _stepLabel(id),
      sub: _stepSub(json['meta']),
      status: switch (status) {
        'done' => RetrievalStatus.done,
        'active' => RetrievalStatus.active,
        _ => RetrievalStatus.pending,
      },
    );
  }

  static String _stepLabel(String id) => switch (id) {
        'parse' => 'Parsed taste profile',
        'filter' => 'Filtered restaurants',
        'search' => 'Vector search across menu',
        'rerank' => 'Re-ranked by your taste',
        'done' => 'Done',
        _ => id,
      };

  static String? _stepSub(dynamic meta) {
    if (meta is! Map<String, dynamic>) return null;
    final count = meta['count'];
    if (count is num) return '${count.toInt()} results';
    return null;
  }

  static String _formatTaste(Map<String, dynamic> t) => [
        if (t['spice'] is num) '🌶 Spice ${t['spice']}/10',
        if (t['richness'] is num) '🥄 Richness ${t['richness']}/10',
        if (t['acidity'] is num) '🍋 Acidity ${t['acidity']}/10',
        if (t['carbs'] is num) '🌾 Carb-heavy ${t['carbs']}/10',
      ].join(' · ');
}

/// Backend representation of [FlavorProfile] for completeness — exported
/// so callers don't have to re-import the data class for marshalling.
typedef BackendFlavorProfile = FlavorProfile;
