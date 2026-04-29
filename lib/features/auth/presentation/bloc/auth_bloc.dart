import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository repository,
    required Stream<void> logoutSignal,
  })  : _repository = repository,
        super(const AuthState.unknown()) {
    on<AuthRestoreRequested>(_onRestore);
    on<AuthLoginRequested>(_onLogin);
    on<AuthSignupRequested>(_onSignup);
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthForcedSignOut>(_onForcedSignOut);

    _logoutSubscription = logoutSignal.listen((_) {
      add(const AuthForcedSignOut());
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<void> _logoutSubscription;

  Future<void> _onRestore(
    AuthRestoreRequested event,
    Emitter<AuthState> emit,
  ) async {
    final hasToken = await _repository.hasStoredToken();
    if (!hasToken) {
      emit(const AuthState.unauthenticated());
      return;
    }
    // Token present — optimistically mark authenticated. The first protected
    // request will refute this via the 401 interceptor if the token is bad.
    emit(AuthState(
      status: AuthStatus.authenticated,
      session: state.session,
    ));
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearError: true));
    try {
      final session = await _repository.login(event.email, event.password);
      emit(AuthState.authenticated(session));
    } on ApiException catch (e) {
      emit(AuthState.unauthenticated(errorMessage: e.message));
    }
  }

  Future<void> _onSignup(
    AuthSignupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearError: true));
    try {
      final session = await _repository.signup(
        fullName: event.fullName,
        email: event.email,
        phone: event.phone,
        password: event.password,
      );
      emit(AuthState.authenticated(session));
    } on ApiException catch (e) {
      emit(AuthState.unauthenticated(errorMessage: e.message));
    }
  }

  Future<void> _onGoogleSignIn(
    AuthGoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearError: true));
    try {
      final session = await _repository.googleSignIn(event.idToken);
      emit(AuthState.authenticated(session));
    } on ApiException catch (e) {
      emit(AuthState.unauthenticated(errorMessage: e.message));
    }
  }

  Future<void> _onSignOut(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _repository.signOut();
    emit(const AuthState.unauthenticated());
  }

  Future<void> _onForcedSignOut(
    AuthForcedSignOut event,
    Emitter<AuthState> emit,
  ) async {
    // Storage is already cleared by the 401 interceptor.
    emit(const AuthState.unauthenticated(
      errorMessage: 'Your session has expired. Please sign in again.',
    ));
  }

  @override
  Future<void> close() async {
    await _logoutSubscription.cancel();
    return super.close();
  }
}
