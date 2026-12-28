import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Minimal Dio adapter for deterministic API client and repository tests.
class FakeDioAdapter implements HttpClientAdapter {
  FakeDioAdapter(this.handler);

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

Response<dynamic> jsonResponse(
  RequestOptions options,
  Object? data, {
  int statusCode = 200,
  Headers? headers,
}) =>
    Response<dynamic>(
      data: data,
      statusCode: statusCode,
      requestOptions: options,
      headers: headers ?? Headers(),
    );
