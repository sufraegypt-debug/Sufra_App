import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sufra_app/core/network/api_client.dart';
import 'package:sufra_app/core/network/api_config.dart';
import 'package:sufra_app/core/network/api_exception.dart';
import 'package:sufra_app/core/network/session_store.dart';
import 'package:sufra_app/core/network/token_store.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Response<dynamic> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final response = handler(options);
    final headers = Map<String, List<String>>.from(response.headers.map);
    headers.putIfAbsent('content-type', () => ['application/json']);
    return ResponseBody.fromString(
      jsonEncode(response.data),
      response.statusCode ?? 200,
      headers: headers,
      statusMessage: response.statusMessage,
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ApiClient', () {
    test('captures sufra_token from Set-Cookie and x-session-id', () async {
      final tokenStore = InMemoryTokenStore();
      final sessionStore = InMemorySessionStore();
      final dio = Dio();
      dio.httpClientAdapter = _FakeAdapter((options) => Response<dynamic>(
            data: {'success': true, 'data': {'ok': true}},
            statusCode: 200,
            requestOptions: options,
            headers: Headers.fromMap({
              'set-cookie': [
                'sufra_token=jwt-abc; Path=/; HttpOnly; SameSite=Lax; Max-Age=604800',
              ],
              'x-session-id': ['guest_123'],
            }),
          ));

      final client = ApiClient(
        dio: dio,
        tokenStore: tokenStore,
        sessionStore: sessionStore,
      );

      final data = await client.get<Map<String, dynamic>>('/auth/me');
      expect(data['ok'], isTrue);
      expect(await tokenStore.read(), 'jwt-abc');
      expect(sessionStore.readSync(), 'guest_123');

      // Subsequent requests carry both headers.
      RequestOptions? seen;
      dio.httpClientAdapter = _FakeAdapter((options) {
        seen = options;
        return Response<dynamic>(
          data: {'success': true, 'data': []},
          statusCode: 200,
          requestOptions: options,
        );
      });
      await client.get<List<dynamic>>('/products');
      expect(
          seen?.headers[ApiConfig.authorizationHeader], 'Bearer jwt-abc');
      expect(seen?.headers[ApiConfig.sessionIdHeader], 'guest_123');
    });

    test('maps 429 to ApiRateLimitException with Retry-After', () async {
      final dio = Dio();
      dio.httpClientAdapter = _FakeAdapter((options) => Response<dynamic>(
            data: {
              'success': false,
              'error': 'RATE_LIMIT_EXCEEDED',
              'message': 'Too many requests.',
            },
            statusCode: 429,
            requestOptions: options,
            headers: Headers.fromMap({'retry-after': ['60']}),
          ));
      final client = ApiClient(dio: dio);

      await expectLater(
        client.get('/products'),
        throwsA(isA<ApiRateLimitException>()
            .having((e) => e.retryAfterSeconds, 'retryAfterSeconds', 60)),
      );
    });

    test('maps 401 to ApiUnauthorizedException and clears token', () async {
      final tokenStore = InMemoryTokenStore();
      await tokenStore.write('expired-jwt');
      final dio = Dio();
      dio.httpClientAdapter = _FakeAdapter((options) => Response<dynamic>(
            data: {
              'success': false,
              'error': 'UNAUTHORIZED',
              'message': 'Token expired.',
            },
            statusCode: 401,
            requestOptions: options,
          ));
      final client = ApiClient(dio: dio, tokenStore: tokenStore);

      Object? caught;
      try {
        await client.get('/auth/me');
      } catch (error) {
        caught = error;
      }
      expect(caught, isA<ApiUnauthorizedException>());
      expect(await tokenStore.read(), isNull);
    });

    test('rejects non-envelope responses', () {
      expect(
        () => ApiClient.unwrapEnvelope({'success': false, 'error': 'BAD'}),
        throwsA(isA<ApiParseException>()),
      );
    });

    test('extracts auth cookie from combined Set-Cookie header', () {
      expect(
        ApiErrorMapper.extractAuthCookie([
          'foo=1; Path=/, sufra_token=abc.def.ghi; Path=/; HttpOnly'
        ]),
        'abc.def.ghi',
      );
    });
  });
}
