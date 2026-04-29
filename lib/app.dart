import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injector.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_scaling.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart' as auth;

class SavorarApp extends StatefulWidget {
  const SavorarApp({super.key});

  @override
  State<SavorarApp> createState() => _SavorarAppState();
}

class _SavorarAppState extends State<SavorarApp> {
  late final AuthBloc _authBloc;
  late final AuthSignal _signal;
  late final GoRouter _router;
  late final StreamSubscription<auth.AuthState> _subscription;

  @override
  void initState() {
    super.initState();
    _authBloc = getIt<AuthBloc>();
    _signal = AuthSignal();
    if (!getIt.isRegistered<AuthSignal>()) {
      getIt.registerSingleton<AuthSignal>(_signal);
    }
    _router = buildAppRouter(_signal);

    _subscription = _authBloc.stream.listen(_onAuthState);
    _onAuthState(_authBloc.state);

    _authBloc.add(const AuthRestoreRequested());
  }

  void _onAuthState(auth.AuthState state) {
    final ready = state.status != auth.AuthStatus.unknown;
    _signal.update(
      signedIn: state.isAuthenticated,
      ready: ready,
      isNewUser: state.session?.isNewUser ?? false,
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    _signal.dispose();
    // AuthBloc is a getIt singleton — let DI own its lifecycle.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>.value(
      value: _authBloc,
      child: MaterialApp.router(
        title: 'Savorar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        routerConfig: _router,
        builder: (context, child) =>
            ScalingProvider(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
