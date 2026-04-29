import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/checkout/presentation/bloc/checkout_bloc.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/discovery/presentation/bloc/discovery_bloc.dart';
import '../../features/discovery/presentation/pages/home_page.dart';
import '../../features/discovery/presentation/pages/search_page.dart';
import '../../features/favorites/presentation/bloc/favorites_bloc.dart';
import '../../features/favorites/presentation/pages/favorites_page.dart';
import '../../features/orders/presentation/bloc/notifications_bloc.dart';
import '../../features/orders/presentation/bloc/order_tracking_bloc.dart';
import '../../features/orders/presentation/bloc/orders_list_bloc.dart';
import '../../features/orders/presentation/pages/notifications_page.dart';
import '../../features/orders/presentation/pages/order_tracking_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/profile/presentation/bloc/payment_methods_bloc.dart';
import '../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../features/profile/presentation/pages/addresses_page.dart';
import '../../features/profile/presentation/pages/payment_methods_page.dart';
import '../../features/profile/presentation/pages/profile_edit_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/restaurant/presentation/bloc/cart_bloc.dart';
import '../../features/restaurant/presentation/bloc/restaurant_bloc.dart';
import '../../features/restaurant/presentation/pages/cart_page.dart';
import '../../features/restaurant/presentation/pages/restaurant_detail_page.dart';
import '../../features/reviews/presentation/bloc/reviews_bloc.dart';
import '../../features/reviews/presentation/pages/leave_review_page.dart';
import '../../features/reviews/presentation/pages/restaurant_reviews_page.dart';
import '../../features/savor_ai/data/repositories/savor_ai_repository.dart';
import '../../features/savor_ai/presentation/bloc/cravings_bloc.dart';
import '../../features/savor_ai/presentation/bloc/savor_ai_chat_bloc.dart';
import '../../features/savor_ai/presentation/bloc/savor_ai_search_bloc.dart';
import '../../features/savor_ai/presentation/bloc/taste_profile_bloc.dart';
import '../../features/savor_ai/presentation/pages/ai_chat_page.dart';
import '../../features/savor_ai/presentation/pages/ai_welcome_page.dart';
import '../../features/savor_ai/presentation/pages/compare_dishes_page.dart';
import '../../features/savor_ai/presentation/pages/cravings_history_page.dart';
import '../../features/savor_ai/presentation/pages/dish_detail_page.dart';
import '../../features/savor_ai/presentation/pages/taste_profile_page.dart';
import '../../features/savor_ai/presentation/pages/vector_results_page.dart';
import '../../features/savor_ai/presentation/pages/voice_mode_page.dart';
import '../di/injector.dart';
import '../theme/app_colors.dart';
import '../widgets/savorar_cart_minibar.dart';
import 'pages/splash_page.dart';

/// Drives `go_router`'s `refreshListenable`. SavorarApp keeps this in sync
/// with the AuthBloc state stream.
class AuthSignal extends ChangeNotifier {
  bool _signedIn = false;
  bool _ready = false;
  bool _isNewUser = false;

  bool get signedIn => _signedIn;
  bool get ready => _ready;

  /// Set when the latest sign-in created the account. The router uses
  /// this to send new users into taste-profile setup before Home.
  /// Cleared once setup finishes via [consumeNewUserFlag].
  bool get isNewUser => _isNewUser;

  void update({
    required bool signedIn,
    required bool ready,
    bool isNewUser = false,
  }) {
    if (_signedIn == signedIn &&
        _ready == ready &&
        _isNewUser == isNewUser) {
      return;
    }
    _signedIn = signedIn;
    _ready = ready;
    _isNewUser = isNewUser;
    notifyListeners();
  }

  void consumeNewUserFlag() {
    if (!_isNewUser) return;
    _isNewUser = false;
    notifyListeners();
  }
}

abstract class AppRoutes {
  static const splash = '/splash';
  static const welcome = '/welcome';

  // Bottom-nav shell branches (Section F.13).
  static const home = '/home';
  static const chat = '/chat';
  static const orders = '/orders';
  static const profile = '/profile';

  // Sub-routes pushed on top of the shell.
  static const search = '/search';
  static const favorites = '/favorites';
  static const savorAi = '/savor-ai';
  static const savorAiChat = '/savor-ai/chat';
  static const savorAiResults = '/savor-ai/results';
  static const savorAiCompare = '/savor-ai/compare';
  static const savorAiHistory = '/savor-ai/cravings';
  static const savorAiTaste = '/savor-ai/taste-profile';
  static const savorAiVoice = '/savor-ai/voice';
  static const savorAiRecommend = '/savor-ai/recommend';
  static String savorAiDish(String id) => '/savor-ai/dish/$id';
  static const promos = '/profile/promos';
  static const notifications = '/notifications';
  static const profileEdit = '/profile/edit';
  static const addresses = '/profile/addresses';
  static const paymentMethods = '/profile/payment-methods';

  static String restaurant(String id) => '/restaurant/$id';

  /// Multi-restaurant cart — single page that groups lines per
  /// restaurant. The legacy single-restaurant signature is preserved
  /// so existing call sites compile during the migration.
  static const cartRoot = '/cart';
  static String cart([String? _]) => cartRoot;
  static String checkout(String restaurantId) => '/checkout/$restaurantId';
  static String orderTracking(String restaurantId, String orderNumber) =>
      '/restaurant/$restaurantId/order/$orderNumber';
  static String restaurantReviews(String id) => '/restaurant/$id/reviews';
  static String leaveReview(String orderId) =>
      '/orders/$orderId/leave-review';
}

const _publicRoutes = <String>{
  AppRoutes.splash,
  AppRoutes.welcome,
};

GoRouter buildAppRouter(AuthSignal signal) {
  final shellNavigatorHomeKey = GlobalKey<NavigatorState>(debugLabel: 'home');
  final shellNavigatorSearchKey =
      GlobalKey<NavigatorState>(debugLabel: 'search');
  final shellNavigatorOrdersKey =
      GlobalKey<NavigatorState>(debugLabel: 'orders');
  final shellNavigatorProfileKey =
      GlobalKey<NavigatorState>(debugLabel: 'profile');
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: signal,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (!signal.ready) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }
      final signedIn = signal.signedIn;
      final isPublic = _publicRoutes.contains(loc);
      // Brand-new accounts go through taste-profile setup before Home.
      const onboardingRoute =
          '${AppRoutes.savorAiTaste}?onboarding=1';
      if (loc == AppRoutes.splash) {
        if (!signedIn) return AppRoutes.welcome;
        return signal.isNewUser ? onboardingRoute : AppRoutes.home;
      }
      if (!signedIn && !isPublic) return AppRoutes.welcome;
      if (signedIn && isPublic && loc != AppRoutes.splash) {
        return signal.isNewUser ? onboardingRoute : AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (_, __) => const WelcomePage(),
      ),

      // Authenticated bottom-nav shell.
      // Tabs match the Savorar design exactly: Home · Search · Orders · Profile.
      // Savor-AI is reached via the blue "Chat our AI…" pill on Home, never
      // from the bottom nav (per the design).
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => _withShellBlocs(
          _HomeShell(navigationShell: navigationShell),
        ),
        branches: [
          StatefulShellBranch(
            navigatorKey: shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, __) => _withDiscoveryBloc(const HomePage()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: shellNavigatorSearchKey,
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (_, __) => _withDiscoveryBloc(const SearchPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: shellNavigatorOrdersKey,
            routes: [
              GoRoute(
                path: AppRoutes.orders,
                builder: (_, __) => _withOrdersListBloc(const OrdersPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: shellNavigatorProfileKey,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, __) => _withProfileBranch(const ProfilePage()),
              ),
            ],
          ),
        ],
      ),

      // Push routes outside the shell (root navigator).
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.savorAi,
        builder: (_, __) => _withSavorAiBlocs(const AiWelcomePage()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.savorAiChat,
        builder: (_, state) => _withSavorAiBlocs(
          AiChatPage(initialQuery: state.uri.queryParameters['q']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.savorAiResults,
        builder: (_, __) => _withSavorAiBlocs(const VectorResultsPage()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.savorAiCompare,
        builder: (_, __) => _withSavorAiBlocs(const CompareDishesPage()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.savorAiHistory,
        builder: (_, __) => _withSavorAiBlocs(const CravingsHistoryPage()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.savorAiTaste,
        builder: (_, state) => _withSavorAiBlocs(
          TasteProfilePage(
            onboarding: state.uri.queryParameters['onboarding'] == '1',
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.savorAiVoice,
        builder: (_, __) => const VoiceModePage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/savor-ai/dish/:id',
        builder: (_, state) => _withCart(
          DishDetailPage(
            dishId: state.pathParameters['id']!,
            repository: getIt<SavorAiRepository>(),
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.favorites,
        builder: (_, __) => _withFavoritesBloc(const FavoritesPage()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.profileEdit,
        builder: (_, __) => _withProfileBlocs(const ProfileEditPage()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.addresses,
        builder: (_, __) => _withProfileBlocs(const AddressesPage()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.paymentMethods,
        builder: (_, __) => _withProfileBlocs(const PaymentMethodsPage()),
      ),

      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.notifications,
        builder: (_, __) => _withNotificationsBloc(const NotificationsPage()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/restaurant/:id',
        builder: (_, state) => _withCart(
          _withRestaurantBloc(
            _withFavoritesBloc(
              RestaurantDetailPage(restaurantId: state.pathParameters['id']!),
            ),
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.cartRoot,
        // Cart pushes onto the root navigator (above the bottom-nav shell),
        // so the shell-level ProfileBloc isn't in scope here. We provide
        // ProfileBloc explicitly so the "Deliver to" strip can read the
        // saved address.
        builder: (_, __) => _withCart(
          _withRestaurantBloc(
            BlocProvider<ProfileBloc>(
              create: (_) => ProfileBloc(getIt())
                ..add(const ProfileLoadRequested())
                ..add(const ProfileAddressesRequested()),
              child: const CartPage(),
            ),
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/restaurant/:id/reviews',
        builder: (_, state) => _withReviewsBloc(
          RestaurantReviewsPage(restaurantId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/restaurant/:id/order/:orderNumber',
        builder: (_, state) => _withOrderTrackingBloc(
          OrderTrackingPage(
            restaurantId: state.pathParameters['id']!,
            orderNumber: state.pathParameters['orderNumber']!,
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/checkout/:id',
        builder: (_, state) => _withCheckoutBlocs(
          CheckoutPage(restaurantId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/orders/:orderId/leave-review',
        builder: (_, state) => _withReviewsBloc(
          LeaveReviewPage(orderId: state.pathParameters['orderId']!),
        ),
      ),
    ],
  );
}

// ----- BLoC scope helpers -----

Widget _withCart(Widget child) =>
    BlocProvider<CartBloc>.value(value: getIt<CartBloc>(), child: child);

/// Provides CartBloc + ProfileBloc to every bottom-nav tab. The Home tab
/// reads `ProfileBloc` to greet the user and show their saved address; the
/// Profile tab reuses the same instance so we don't load twice.
Widget _withShellBlocs(Widget child) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<CartBloc>.value(value: getIt<CartBloc>()),
      BlocProvider<ProfileBloc>(
        create: (_) => ProfileBloc(getIt())
          ..add(const ProfileLoadRequested())
          ..add(const ProfileAddressesRequested()),
      ),
      BlocProvider<FavoritesBloc>(
        create: (_) => FavoritesBloc(getIt())..add(const FavoritesLoadRequested()),
      ),
    ],
    child: child,
  );
}

/// The Profile branch only needs `PaymentMethodsBloc` on top of the
/// shell-level `ProfileBloc`.
Widget _withProfileBranch(Widget child) {
  return BlocProvider<PaymentMethodsBloc>(
    create: (_) => PaymentMethodsBloc(getIt()),
    child: child,
  );
}

Widget _withDiscoveryBloc(Widget child) {
  return BlocProvider<DiscoveryBloc>(
    create: (_) => DiscoveryBloc(getIt()),
    child: child,
  );
}

Widget _withSavorAiBlocs(Widget child) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<SavorAiChatBloc>(
        create: (_) => SavorAiChatBloc(getIt<SavorAiRepository>()),
      ),
      BlocProvider<SavorAiSearchBloc>(
        create: (_) => SavorAiSearchBloc(getIt<SavorAiRepository>()),
      ),
      BlocProvider<TasteProfileBloc>(
        create: (_) => TasteProfileBloc(getIt<SavorAiRepository>()),
      ),
      BlocProvider<CravingsBloc>(
        create: (_) => CravingsBloc(getIt<SavorAiRepository>()),
      ),
    ],
    child: child,
  );
}

Widget _withOrdersListBloc(Widget child) {
  return BlocProvider<OrdersListBloc>(
    create: (_) => OrdersListBloc(getIt()),
    child: child,
  );
}

Widget _withNotificationsBloc(Widget child) {
  return BlocProvider<NotificationsBloc>(
    create: (_) => NotificationsBloc(getIt()),
    child: child,
  );
}

Widget _withProfileBlocs(Widget child) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<ProfileBloc>(
        create: (_) => ProfileBloc(getIt())..add(const ProfileLoadRequested()),
      ),
      BlocProvider<PaymentMethodsBloc>(
        create: (_) => PaymentMethodsBloc(getIt()),
      ),
    ],
    child: child,
  );
}

Widget _withFavoritesBloc(Widget child) {
  return BlocProvider<FavoritesBloc>(
    create: (_) => FavoritesBloc(getIt())..add(const FavoritesLoadRequested()),
    child: child,
  );
}

Widget _withRestaurantBloc(Widget child) {
  return BlocProvider<RestaurantBloc>(
    create: (_) => RestaurantBloc(getIt()),
    child: child,
  );
}

Widget _withReviewsBloc(Widget child) {
  return BlocProvider<ReviewsBloc>(
    create: (_) => ReviewsBloc(getIt()),
    child: child,
  );
}

Widget _withOrderTrackingBloc(Widget child) {
  return BlocProvider<OrderTrackingBloc>(
    create: (_) => OrderTrackingBloc(
      repository: getIt(),
      ws: getIt(),
    ),
    child: child,
  );
}

Widget _withCheckoutBlocs(Widget child) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<CheckoutBloc>(create: (_) => CheckoutBloc(getIt())),
      BlocProvider<ProfileBloc>(create: (_) => ProfileBloc(getIt())),
    ],
    child: child,
  );
}

/// Kicks off a `RestaurantLoadRequested` so child pages (e.g. CartPage,
/// CustomizeSheet) can read restaurant info from `RestaurantBloc.state`.
class _RestaurantPreloader extends StatefulWidget {
  const _RestaurantPreloader({required this.restaurantId, required this.child});
  final String restaurantId;
  final Widget child;

  @override
  State<_RestaurantPreloader> createState() => _RestaurantPreloaderState();
}

class _RestaurantPreloaderState extends State<_RestaurantPreloader> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<RestaurantBloc>();
    if (bloc.state.restaurant?.id != widget.restaurantId) {
      bloc.add(RestaurantLoadRequested(widget.restaurantId));
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ----- Bottom-nav shell scaffold (Section F.13) -----

class _HomeShell extends StatelessWidget {
  const _HomeShell({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: navigationShell),
          // Site-wide Cart Mini-bar — floats just above the tab bar.
          // The Scaffold's body already sits flush atop bottomNavigationBar,
          // so a 0 offset (plus the bar's own 8px self-pad) places it
          // immediately above the nav.
          const SavorarCartMinibar(bottomOffset: 0),
        ],
      ),
      bottomNavigationBar: _SavorarBottomNav(
        currentIndex: navigationShell.currentIndex,
        onTap: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
      ),
    );
  }
}

class _SavorarBottomNav extends StatelessWidget {
  const _SavorarBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  // Tabs match the Savorar design's `phone.jsx` TabBar exactly.
  static const _items = <_NavItem>[
    _NavItem(
      label: 'Home',
      iconActive: Icons.home_rounded,
      iconInactive: Icons.home_outlined,
    ),
    _NavItem(
      label: 'Search',
      iconActive: Icons.search_rounded,
      iconInactive: Icons.search_rounded,
    ),
    _NavItem(
      label: 'Orders',
      iconActive: Icons.receipt_long,
      iconInactive: Icons.receipt_long_outlined,
    ),
    _NavItem(
      label: 'Profile',
      iconActive: Icons.person,
      iconInactive: Icons.person_outline,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bg,
        border: Border(top: BorderSide(color: AppColors.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavTab(
                    item: _items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.iconActive,
    required this.iconInactive,
  });
  final String label;
  final IconData iconActive;
  final IconData iconInactive;
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.text : AppColors.text3;
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            selected ? item.iconActive : item.iconInactive,
            color: color,
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
