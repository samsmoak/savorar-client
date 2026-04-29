/// Build-time configuration. All values come from `--dart-define` so no
/// secrets or environment-specific URLs ever live in source.
class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'SAVORAR_API_BASE_URL',
    defaultValue: 'https://restaurant-saas-api-ehcmeros6a-uc.a.run.app',
  );

  static const String wsBaseUrl = String.fromEnvironment(
    'SAVORAR_WS_BASE_URL',
    defaultValue: 'wss://restaurant-saas-api-ehcmeros6a-uc.a.run.app',
  );

  // Web / server OAuth client id — this is what google_sign_in passes as
  // `serverClientId`, and the backend validates the id_token's audience
  // against the SAME value (env `GOOGLE_OAUTH_CLIENT_ID`). The default below
  // is the project's existing web client; pass --dart-define to override.
  static const String googleOAuthClientId = String.fromEnvironment(
    'SAVORAR_GOOGLE_OAUTH_CLIENT_ID',
    defaultValue:
        '17256259689-6famptb5n1s7e3npavtrhrnqd6pt51lm.apps.googleusercontent.com',
  );

  static const String stripePublishableKey = String.fromEnvironment(
    'SAVORAR_STRIPE_PUBLISHABLE_KEY',
  );

  static const String googleMapsApiKey = String.fromEnvironment(
    'SAVORAR_MAPS_API_KEY',
  );

  static bool get hasStripeKey => stripePublishableKey.isNotEmpty;
  static bool get hasGoogleOAuth => googleOAuthClientId.isNotEmpty;
  static bool get hasMapsKey => googleMapsApiKey.isNotEmpty;
}
