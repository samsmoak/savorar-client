/// Every URL path used by the Savorar app. Paths only — the base URL is
/// supplied by `ApiClient` from `AppConfig.apiBaseUrl`. WebSocket paths use
/// the `wsBaseUrl` instead and are exposed under the `ws` namespace.
class ApiEndpoints {
  const ApiEndpoints._();

  // ---- Auth (Section A.2) ----
  static const String authSignupCustomer = '/api/auth/signup/customer';
  static const String authLogin = '/api/auth/login';
  static const String authGoogle = '/api/auth/google';
  static const String authEmailAvailable = '/api/auth/email-available';
  static const String authSignout = '/api/auth/signout';
  static const String authMemberships = '/api/auth/memberships';

  // ---- Customer profile + addresses (A.3) ----
  static const String meProfile = '/api/me/profile';
  static const String meAddresses = '/api/me/addresses';
  static String meAddressById(String id) => '/api/me/addresses/$id';

  // ---- Restaurant discovery — public (A.4) ----
  static String restaurantById(String id) => '/api/restaurants/$id';
  static String restaurantFull(String id) => '/api/r/$id/restaurant';
  static String restaurantStatus(String id) =>
      '/api/r/$id/restaurant/status';
  static String restaurantMenu(String id) => '/api/r/$id/menu';

  // ---- Discovery list + search (B.1 — backend additions) ----
  static const String restaurantList = '/api/restaurants';
  static const String restaurantSearch = '/api/restaurants/search';
  static const String restaurantSearchSuggest =
      '/api/restaurants/search/suggest';
  static const String aiSearch = '/api/ai/search';
  static const String aiChat = '/api/ai/chat';

  // ---- Orders + checkout (A.5) ----
  static String checkoutCreateIntent(String restaurantId) =>
      '/api/r/$restaurantId/checkout/create-intent';
  static String orderTracking(String restaurantId, String orderNumber) =>
      '/api/r/$restaurantId/orders/$orderNumber';
  static const String myOrders = '/api/me/orders';
  static const String myPaymentMethods = '/api/me/payment-methods';
  static const String myPaymentMethodSetupIntent =
      '/api/me/payment-methods/setup-intent';
  static String myPaymentMethodById(String id) =>
      '/api/me/payment-methods/$id';

  // ---- Favorites (B.6) ----
  static const String myFavorites = '/api/me/favorites';
  static String myFavoriteById(String restaurantId) =>
      '/api/me/favorites/$restaurantId';

  // ---- Reviews (B.4) ----
  // The backend mounts reviews under the tenant-resolver group, NOT under
  // /api/restaurants/:id (which is the discovery namespace). Path differs
  // from the spec — implementation is authoritative.
  static const String myReviews = '/api/me/reviews';
  static String restaurantReviews(String restaurantId) =>
      '/api/r/$restaurantId/reviews';

  // ---- Notifications (§8) ----
  static const String myNotifications = '/api/me/notifications';
  static const String myNotificationsMarkRead = '/api/me/notifications/read';

  // ---- Customer uploads (B.8) ----
  static const String myUploadsPresign = '/api/me/uploads/presign';

  // ---- WebSockets (A.6) ----
  static String wsOrderTracking(String orderNumber) =>
      '/ws/orders/$orderNumber';
}
