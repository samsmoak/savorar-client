import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../data/models/notification.dart';
import '../../data/repositories/notifications_repository.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object?> get props => const [];
}

class NotificationsLoadRequested extends NotificationsEvent {
  const NotificationsLoadRequested();
}

class NotificationsMarkAllReadRequested extends NotificationsEvent {
  const NotificationsMarkAllReadRequested();
}

enum NotificationsStatus { idle, loading, ready, error }

class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = NotificationsStatus.idle,
    this.notifications = const [],
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<AppNotification> notifications;
  final String? errorMessage;

  bool get hasUnread => notifications.any((n) => !n.read);

  NotificationsState copyWith({
    NotificationsStatus? status,
    List<AppNotification>? notifications,
    String? errorMessage,
    bool clearError = false,
  }) =>
      NotificationsState(
        status: status ?? this.status,
        notifications: notifications ?? this.notifications,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [status, notifications, errorMessage];
}

class NotificationsBloc
    extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc(this._repository) : super(const NotificationsState()) {
    on<NotificationsLoadRequested>(_load);
    on<NotificationsMarkAllReadRequested>(_markAllRead);
  }

  final NotificationsRepository _repository;

  Future<void> _load(
    NotificationsLoadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(state.copyWith(status: NotificationsStatus.loading, clearError: true));
    try {
      final items = await _repository.list();
      emit(state.copyWith(status: NotificationsStatus.ready, notifications: items));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: NotificationsStatus.error,
        errorMessage: e.message,
      ));
    }
  }

  Future<void> _markAllRead(
    NotificationsMarkAllReadRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    try {
      await _repository.markRead();
      final updated = state.notifications
          .map((n) => AppNotification(
                id: n.id,
                kind: n.kind,
                title: n.title,
                body: n.body,
                iconEmoji: n.iconEmoji,
                read: true,
                createdAt: n.createdAt,
                color: n.color,
                deepLink: n.deepLink,
              ))
          .toList(growable: false);
      emit(state.copyWith(notifications: updated));
    } on ApiException {
      // silently ignore — UI already reflects the optimistic update attempt
    }
  }
}
