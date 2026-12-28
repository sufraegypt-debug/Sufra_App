import 'package:dio/dio.dart';

import 'api_config.dart';
import 'api_exception.dart';
import 'session_store.dart';
import 'token_store.dart';

/// Single Dio client for the whole app (§7, §8).
/// - 10 s timeouts, apex base URL `https://sufra.site/api/v1`.
/// - Unwraps `{success, data}` envelopes; maps failures to [ApiException].
/// - Sends `x-session-id` and `Authorization: Bearer` when available.
/// - Captures `sufra_token` from Set-Cookie and `x-session-id` from headers.
class ApiClient {
  ApiClient({
    Dio? dio,
    TokenStore? tokenStore,
    SessionStore? sessionStore,
  })  : tokenStore = tokenStore ?? InMemoryTokenStore(),
        sessionStore = sessionStore ?? InMemorySessionStore(),
        _dio = dio ?? _buildDio() {
    _dio.interceptors.add(_SufraInterceptor(
      tokenStore: this.tokenStore,
      sessionStore: this.sessionStore,
    ));
  }

  final Dio _dio;
  final TokenStore tokenStore;
  final SessionStore sessionStore;

  static Dio _buildDio() => Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout: ApiConfig.timeout,
          sendTimeout: ApiConfig.timeout,
          receiveTimeout: ApiConfig.timeout,
          headers: {
            Headers.contentTypeHeader: 'application/json',
            Headers.acceptHeader: 'application/json',
          },
        ),
      );

  /// Test hook to inject a mock adapter.
  Dio get dio => _dio;

  Future<T> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) =>
      _request<T>(
        'GET',
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );

  Future<T> post<T>(
    String path, {
    Object? data,
    CancelToken? cancelToken,
  }) =>
      _request<T>('POST', path, data: data, cancelToken: cancelToken);

  Future<T> patch<T>(
    String path, {
    Object? data,
  }) =>
      _request<T>('PATCH', path, data: data);

  Future<T> delete<T>(
    String path, {
    Object? data,
  }) =>
      _request<T>('DELETE', path, data: data);

  Future<T> _request<T>(
    String method,
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? data,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        queryParameters: queryParameters,
        data: data,
        cancelToken: cancelToken,
        options: Options(method: method),
      );
      return unwrapEnvelope<T>(response.data);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        await tokenStore.clear();
      }
      throw ApiErrorMapper.fromDioError(error);
    }
  }

  /// Unwraps `{ "success": true, "data": ... }` (§1.2).
  static T unwrapEnvelope<T>(dynamic body) {
    if (body is Map<String, dynamic> && body['success'] == true) {
      final data = body['data'];
      if (T == dynamic) return data as T;
      if (data is T) return data;
      throw ApiParseException('Unexpected data type for $T.');
    }
    throw const ApiParseException('Response did not contain a success envelope.');
  }
}

class _SufraInterceptor extends Interceptor {
  _SufraInterceptor({
    required this.tokenStore,
    required this.sessionStore,
  });

  final TokenStore tokenStore;
  final SessionStore sessionStore;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenStore.read();
    if (token != null && token.isNotEmpty) {
      options.headers[ApiConfig.authorizationHeader] = 'Bearer $token';
    }
    final sessionId = sessionStore.readSync();
    if (sessionId != null && sessionId.isNotEmpty) {
      options.headers[ApiConfig.sessionIdHeader] = sessionId;
    }
    super.onRequest(options, handler);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final setCookie = response.headers['set-cookie'];
    final sessionId = ApiErrorMapper.extractCartSession(
      {
        ApiConfig.sessionIdHeader: response.headers.value(
          ApiConfig.sessionIdHeader,
        ),
      },
      setCookie,
    );
    if (sessionId != null) {
      await sessionStore.write(sessionId);
    }

    final token = ApiErrorMapper.extractAuthCookie(setCookie);
    if (token != null) {
      await tokenStore.write(token);
    }

    super.onResponse(response, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      await tokenStore.clear();
    }
    super.onError(err, handler);
  }
}
