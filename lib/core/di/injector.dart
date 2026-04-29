import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/data/sources/auth_remote_data_source.dart';
import '../../features/auth/data/sources/google_auth_service.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/chat/data/repositories/chat_repository.dart';
import '../../features/chat/data/sources/chat_remote_data_source.dart';
import '../../features/checkout/data/repositories/checkout_repository.dart';
import '../../features/checkout/data/sources/checkout_remote_data_source.dart';
import '../../features/discovery/data/repositories/discovery_repository.dart';
import '../../features/discovery/data/sources/discovery_remote_data_source.dart';
import '../../features/favorites/data/repositories/favorites_repository.dart';
import '../../features/favorites/data/sources/favorites_remote_data_source.dart';
import '../../features/orders/data/repositories/notifications_repository.dart';
import '../../features/orders/data/repositories/orders_repository.dart';
import '../../features/orders/data/sources/notifications_remote_data_source.dart';
import '../../features/orders/data/sources/orders_remote_data_source.dart';
import '../../features/profile/data/repositories/payment_methods_repository.dart';
import '../../features/profile/data/repositories/profile_repository.dart';
import '../../features/profile/data/sources/payment_methods_remote_data_source.dart';
import '../../features/profile/data/sources/profile_remote_data_source.dart';
import '../../features/restaurant/data/repositories/restaurant_repository.dart';
import '../../features/restaurant/data/sources/restaurant_remote_data_source.dart';
import '../../features/restaurant/presentation/bloc/cart_bloc.dart';
import '../../features/reviews/data/repositories/reviews_repository.dart';
import '../../features/reviews/data/sources/reviews_remote_data_source.dart';
import '../../features/savor_ai/data/repositories/savor_ai_repository.dart';
import '../../features/savor_ai/data/sources/savor_ai_remote_data_source.dart';
import '../network/api_client.dart';
import '../network/websocket_client.dart';
import '../services/location_service.dart';
import '../services/places_service.dart';
import '../services/voice_service.dart';
import '../storage/secure_storage.dart';

final GetIt getIt = GetIt.instance;

/// 401 logout signal — emitted by [UnauthorizedInterceptor] on every 401.
final StreamController<void> _logoutController =
    StreamController<void>.broadcast();

Future<void> configureDependencies() async {
  if (getIt.isRegistered<SecureStorageService>()) return;

  // Core infrastructure
  getIt.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(),
  );

  getIt.registerLazySingleton<Stream<void>>(
    () => _logoutController.stream,
    instanceName: 'logout',
  );

  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      storage: getIt<SecureStorageService>(),
      logoutSink: _logoutController.sink,
    ),
  );

  getIt.registerLazySingleton<WebSocketClient>(() => WebSocketClient());

  // Auth
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<GoogleAuthService>(() => GoogleAuthService());
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepository(
      remote: getIt<AuthRemoteDataSource>(),
      storage: getIt<SecureStorageService>(),
    ),
  );
  getIt.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      repository: getIt<AuthRepository>(),
      logoutSignal: getIt<Stream<void>>(instanceName: 'logout'),
    ),
  );

  // Profile + payment methods
  getIt.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepository(getIt<ProfileRemoteDataSource>()),
  );
  getIt.registerLazySingleton<PaymentMethodsRemoteDataSource>(
    () => PaymentMethodsRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<PaymentMethodsRepository>(
    () => PaymentMethodsRepository(getIt<PaymentMethodsRemoteDataSource>()),
  );

  // Discovery
  getIt.registerLazySingleton<DiscoveryRemoteDataSource>(
    () => DiscoveryRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<DiscoveryRepository>(
    () => DiscoveryRepository(getIt<DiscoveryRemoteDataSource>()),
  );

  // Restaurant
  getIt.registerLazySingleton<RestaurantRemoteDataSource>(
    () => RestaurantRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<RestaurantRepository>(
    () => RestaurantRepository(getIt<RestaurantRemoteDataSource>()),
  );

  // Cart is a singleton because the cart persists across restaurant pages,
  // checkout, and the bottom-nav shell.
  getIt.registerLazySingleton<CartBloc>(() => CartBloc());

  // Tracks which order IDs the user has already rated, so the CTA hides
  // after a review is submitted without requiring a backend round-trip.
  getIt.registerLazySingleton<ValueNotifier<Set<String>>>(
    () => ValueNotifier<Set<String>>({}),
    instanceName: 'reviewedOrders',
  );

  // Checkout
  getIt.registerLazySingleton<CheckoutRemoteDataSource>(
    () => CheckoutRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<CheckoutRepository>(
    () => CheckoutRepository(getIt<CheckoutRemoteDataSource>()),
  );

  // Orders
  getIt.registerLazySingleton<OrdersRemoteDataSource>(
    () => OrdersRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<OrdersRepository>(
    () => OrdersRepository(getIt<OrdersRemoteDataSource>()),
  );

  // Notifications
  getIt.registerLazySingleton<NotificationsRemoteDataSource>(
    () => NotificationsRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepository(getIt<NotificationsRemoteDataSource>()),
  );

  // Favorites
  getIt.registerLazySingleton<FavoritesRemoteDataSource>(
    () => FavoritesRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepository(getIt<FavoritesRemoteDataSource>()),
  );

  // Reviews
  getIt.registerLazySingleton<ReviewsRemoteDataSource>(
    () => ReviewsRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<ReviewsRepository>(
    () => ReviewsRepository(getIt<ReviewsRemoteDataSource>()),
  );

  // Chat
  getIt.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepository(getIt<ChatRemoteDataSource>()),
  );

  // Savor-AI — real backend implementation (HTTP + SSE).
  // See BACKEND_REQUIREMENTS.md for the full contract.
  getIt.registerLazySingleton<SavorAiRemoteDataSource>(
    () => SavorAiRemoteDataSource(getIt<ApiClient>()),
  );
  getIt.registerLazySingleton<SavorAiRepository>(
    () => SavorAiRepositoryImpl(getIt<SavorAiRemoteDataSource>()),
  );

  // Voice (Savor-AI A4 voice mode + chat composer mic).
  getIt.registerLazySingleton<VoiceService>(() => VoiceService());

  // Location + Places (address autocomplete and GPS).
  getIt.registerLazySingleton<PlacesService>(() => PlacesService());
  getIt.registerLazySingleton<LocationService>(() => LocationService());
}
