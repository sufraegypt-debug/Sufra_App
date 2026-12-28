/// API configuration from §1 and §7 of the implementation plan.
abstract final class ApiConfig {
  static const String baseUrl = 'https://sufra.site/api/v1';
  static const Duration timeout = Duration(seconds: 10);

  static const String healthUrl = 'https://sufra.site/api/health';
  static const String sessionIdHeader = 'x-session-id';
  static const String authorizationHeader = 'Authorization';
  static const String setCookieHeader = 'Set-Cookie';
  static const String cartSessionCookieName = 'sufra_cart_session';
  static const String authCookieName = 'sufra_token';
}

abstract final class ApiEndpoints {
  static const String products = '/products';
  static String product(String idOrSlug) => '/products/$idOrSlug';
  static const String categories = '/categories';
  static const String pricingCalculate = '/pricing/calculate';
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static String cartItem(String id) => '/cart/items/$id';
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String google = '/auth/google';
  static const String logout = '/auth/logout';
}
