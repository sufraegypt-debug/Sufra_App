import 'package:dio/dio.dart';

import 'api_config.dart';

/// Small sealed hierarchy for API failures (§1.2, §1.4, §8).
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}

final class ApiNetworkException extends ApiException {
  const ApiNetworkException(super.message);
}

final class ApiParseException extends ApiException {
  const ApiParseException(super.message);
}

final class ApiRateLimitException extends ApiException {
  const ApiRateLimitException(super.message, {this.retryAfterSeconds});

  final int? retryAfterSeconds;
}

final class ApiUnauthorizedException extends ApiException {
  const ApiUnauthorizedException(super.message, {required this.code});

  final String code;
}

final class ApiValidationException extends ApiException {
  const ApiValidationException(super.message, {this.details});

  final Object? details;
}

final class ApiServerException extends ApiException {
  const ApiServerException(
    super.message, {
    required this.statusCode,
    required this.code,
    this.details,
  });

  final int statusCode;
  final String code;
  final Object? details;
}

/// Maps Dio/network failures onto the sealed hierarchy.
abstract final class ApiErrorMapper {
  static ApiException fromDioError(DioException error) {
    final response = error.response;
    if (response == null) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return const ApiNetworkException('خطأ في الشبكة. حاول تاني.');
        case DioExceptionType.cancel:
          return const ApiNetworkException('خطأ في الشبكة. حاول تاني.');
        case DioExceptionType.badCertificate:
        case DioExceptionType.badResponse:
        case DioExceptionType.transformTimeout:
        case DioExceptionType.unknown:
          return const ApiNetworkException('خطأ في الشبكة. حاول تاني.');
      }
    }

    final status = response.statusCode ?? 0;
    final body = response.data;
    final envelope = body is Map<String, dynamic> ? body : <String, dynamic>{};
    final code = envelope['error'] is String
        ? envelope['error'] as String
        : 'HTTP_$status';
    final message = envelope['message'] is String
        ? envelope['message'] as String
        : 'حصل خطأ.';
    final details = envelope['details'];

    if (status == 401) {
      return ApiUnauthorizedException(message, code: code);
    }
    if (status == 429) {
      final retry = response.headers.value('Retry-After');
      return ApiRateLimitException(
        message,
        retryAfterSeconds: int.tryParse(retry ?? ''),
      );
    }
    if (status == 400 && code == 'VALIDATION_ERROR') {
      return ApiValidationException(message, details: details);
    }
    return ApiServerException(
      message,
      statusCode: status,
      code: code,
      details: details,
    );
  }

  /// Extracts the token from a raw Set-Cookie header list (§3.2, §8).
  /// HttpOnly blocks browser JS, not an HTTP client reading response headers.
  static String? extractAuthCookie(List<String>? setCookieHeaders) {
    if (setCookieHeaders == null) return null;
    for (final header in setCookieHeaders) {
      for (final part in header.split(',')) {
        final segment = part.trim();
        if (!segment.startsWith('${ApiConfig.authCookieName}=')) continue;
        final value = segment.substring(ApiConfig.authCookieName.length + 1);
        final token = value.split(';').first.trim();
        if (token.isNotEmpty) return token;
      }
    }
    return null;
  }

  /// Extracts the guest cart session id from x-session-id or Set-Cookie (§3.10).
  static String? extractCartSession(
    Map<String, dynamic>? headers,
    List<String>? setCookieHeaders,
  ) {
    final fromHeader = headers?[ApiConfig.sessionIdHeader] ??
        headers?['x-session-id'.toLowerCase()];
    if (fromHeader is String && fromHeader.isNotEmpty) return fromHeader;
    if (setCookieHeaders == null) return null;
    for (final header in setCookieHeaders) {
      for (final part in header.split(',')) {
        final segment = part.trim();
        if (!segment.startsWith('${ApiConfig.cartSessionCookieName}=')) continue;
        final value =
            segment.substring(ApiConfig.cartSessionCookieName.length + 1);
        final id = value.split(';').first.trim();
        if (id.isNotEmpty) return id;
      }
    }
    return null;
  }
}
