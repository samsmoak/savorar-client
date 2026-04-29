import 'dart:async';

import '../models/ai_chat_message.dart';
import '../models/craving.dart';
import '../models/dish_match.dart';
import '../models/taste_profile.dart';
import '../sources/savor_ai_remote_data_source.dart';

/// Public interface for Savor-AI features. The implementation talks
/// to the backend over HTTP + SSE — see `BACKEND_REQUIREMENTS.md` for
/// the full contract.
abstract class SavorAiRepository {
  /// Streams AI turns produced from a single user prompt. Each emitted
  /// [AiChatMessage] is appended to the conversation by the bloc.
  Stream<AiChatMessage> chat(String prompt, {TasteProfile? taste});

  Future<List<DishMatch>> search({
    required String query,
    TasteProfile? taste,
    Map<String, String> filters = const {},
  });

  Future<DishMatch> dish(String id);

  Future<TasteProfile> getTasteProfile();
  Future<TasteProfile> putTasteProfile(TasteProfile profile);

  Future<List<Craving>> cravings();
  Future<void> pinCraving(String id, {bool pinned = true});
  Future<void> deleteCraving(String id);
}

/// HTTP/SSE-backed repository. Delegates to [SavorAiRemoteDataSource]
/// and accumulates SSE events from `POST /v1/taste/chat` into discrete
/// `AiChatMessage` updates so the UI never has to reason about
/// streaming JSON itself.
class SavorAiRepositoryImpl implements SavorAiRepository {
  SavorAiRepositoryImpl(this._remote);

  final SavorAiRemoteDataSource _remote;

  @override
  Stream<AiChatMessage> chat(String prompt, {TasteProfile? taste}) async* {
    final steps = <RetrievalStep>[];
    final sources = <AiSource>[];
    AiChatMessage? answer;

    await for (final json in _remote.streamChat(message: prompt)) {
      final type = json['type'] as String? ?? '';
      switch (type) {
        case 'clarify':
          yield SavorAiRemoteDataSource.clarifyMessage(json);
        case 'step':
          final step = SavorAiRemoteDataSource.retrievalStep(json);
          // Replace the matching step (by id) so a `pending → active →
          // done` transition mutates a single bubble entry.
          final idx = steps.indexWhere((s) => s.id == step.id);
          if (idx >= 0) {
            steps[idx] = step;
          } else {
            steps.add(step);
          }
          yield AiChatMessage(
            role: AiRole.assistant,
            content: 'Searching…',
            steps: List<RetrievalStep>.unmodifiable(steps),
          );
        case 'answer':
          answer = SavorAiRemoteDataSource.answerMessage(json);
          sources.addAll(answer.sources);
          yield answer;
        case 'followups':
          final chips = (json['chips'] as List? ?? const [])
              .whereType<String>()
              .toList(growable: false);
          if (answer == null) {
            yield AiChatMessage(
              role: AiRole.assistant,
              content: '',
              suggestions: chips,
            );
          } else {
            yield AiChatMessage(
              role: AiRole.assistant,
              content: answer.content,
              sources: answer.sources,
              matchCount: answer.matchCount,
              suggestions: chips,
            );
          }
      }
    }
  }

  @override
  Future<List<DishMatch>> search({
    required String query,
    TasteProfile? taste,
    Map<String, String> filters = const {},
  }) =>
      _remote.search(query: query, filters: filters);

  @override
  Future<DishMatch> dish(String id) => _remote.dish(id);

  @override
  Future<TasteProfile> getTasteProfile() => _remote.getTasteProfile();

  @override
  Future<TasteProfile> putTasteProfile(TasteProfile profile) =>
      _remote.putTasteProfile(profile);

  @override
  Future<List<Craving>> cravings() => _remote.listCravings();

  @override
  Future<void> pinCraving(String id, {bool pinned = true}) =>
      _remote.pinCraving(id, pinned: pinned);

  @override
  Future<void> deleteCraving(String id) => _remote.deleteCraving(id);
}
