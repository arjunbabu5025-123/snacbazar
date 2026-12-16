import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Shared persistent HTTP client with connection pooling and timeouts.
class ApiClient {
  ApiClient._() {
    _httpClient = HttpClient()
      ..connectionTimeout = connectTimeout
      ..idleTimeout = const Duration(seconds: 15)
      ..maxConnectionsPerHost = 6;
    _client = IOClient(_httpClient);
  }

  static final ApiClient instance = ApiClient._();

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration defaultTimeout = Duration(seconds: 15);
  static const Duration externalTimeout = Duration(seconds: 10);
  static const Duration uploadTimeout = Duration(seconds: 45);

  late HttpClient _httpClient;
  late http.Client _client;
  Dio? _downloadDio;

  http.Client get rawClient => _client;

  Dio get downloadDio {
    return _downloadDio ??= Dio(
      BaseOptions(
        connectTimeout: connectTimeout,
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: defaultTimeout,
      ),
    );
  }

  Future<http.Response> get(
    Uri url, {
    Map<String, String>? headers,
    Duration timeout = defaultTimeout,
  }) {
    return _client.get(url, headers: headers).timeout(timeout);
  }

  Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    Duration timeout = defaultTimeout,
  }) {
    return _client
        .post(url, headers: headers, body: body, encoding: encoding)
        .timeout(timeout);
  }

  Future<http.Response> delete(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
    Duration timeout = defaultTimeout,
  }) {
    return _client
        .delete(url, headers: headers, body: body, encoding: encoding)
        .timeout(timeout);
  }

  Future<http.StreamedResponse> send(
    http.BaseRequest request, {
    Duration timeout = uploadTimeout,
  }) {
    return _client.send(request).timeout(timeout);
  }

  Future<http.Response> sendAndRead(
    http.BaseRequest request, {
    Duration timeout = uploadTimeout,
  }) async {
    final streamed = await send(request, timeout: timeout);
    return http.Response.fromStream(streamed).timeout(timeout);
  }

  void logError(String tag, Object error) {
    if (kDebugMode) {
      debugPrint('ApiClient [$tag]: $error');
    }
  }

  void close({bool force = false}) {
    _client.close();
    _httpClient.close(force: force);
    _downloadDio?.close(force: force);
    _downloadDio = null;
    _httpClient = HttpClient()
      ..connectionTimeout = connectTimeout
      ..idleTimeout = const Duration(seconds: 15)
      ..maxConnectionsPerHost = 6;
    _client = IOClient(_httpClient);
  }
}
