import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

typedef Json = Map<String, dynamic>;

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.status,
    this.fields = const {},
    this.retryAfter,
    this.outcomeMayBeUnknown = false,
  });

  final String message;
  final int? status;
  final Map<String, List<String>> fields;
  final Duration? retryAfter;
  final bool outcomeMayBeUnknown;

  @override
  String toString() => message;
}

/// The phone receives only its user token. Travel and AI keys stay in Laravel.
class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = (baseUrl ?? defaultBaseUrl).replaceFirst(RegExp(r'/+$'), '');

  static String get defaultBaseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return configured;
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    return 'http://$host:8000/api/v1';
  }

  final http.Client _client;
  final String baseUrl;
  String? token;
  VoidCallback? onUnauthenticated;

  Future<Json> request(
    String method,
    String path, {
    Json? body,
    String? idempotencyKey,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final uri = Uri.parse('$baseUrl/$path');
    final request = http.Request(method, uri)
      ..headers.addAll({
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
        'Idempotency-Key': ?idempotencyKey,
      });
    if (body != null) request.body = jsonEncode(body);

    final sentToken = token;
    late http.Response response;
    try {
      // Timeout covers both receiving headers and downloading the response.
      response = await (() async {
        return http.Response.fromStream(await _client.send(request));
      })().timeout(timeout);
    } on TimeoutException {
      throw ApiException(
        'The connection took too long. Check your connection and try again.',
        outcomeMayBeUnknown: method != 'GET',
      );
    } on http.ClientException {
      throw ApiException(
        'Cannot connect. Check your internet connection and try again.',
        outcomeMayBeUnknown: method != 'GET',
      );
    }

    Json data = {};
    try {
      final decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
      if (decoded is! Json) throw const FormatException();
      data = decoded;
    } on FormatException {
      throw ApiException(
        'The service returned an unexpected response. Please try again later.',
        status: response.statusCode,
        outcomeMayBeUnknown: method != 'GET',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    if (response.statusCode == 401 && sentToken != null && token == sentToken) {
      token = null;
      onUnauthenticated?.call();
    }
    final fields = <String, List<String>>{};
    if (data['errors'] is Map) {
      for (final entry in (data['errors'] as Map).entries) {
        if (entry.value is List) {
          fields[entry.key.toString()] = (entry.value as List)
              .map((value) => value.toString())
              .toList();
        }
      }
    }
    final retry = int.tryParse(response.headers['retry-after'] ?? '');
    final message = switch (response.statusCode) {
      401 => 'Your session has expired. Please sign in again.',
      429 => 'Please wait ${retry ?? 60} seconds before trying again.',
      >= 500 =>
        'The service is temporarily unavailable. Please try again later.',
      _ =>
        fields.isNotEmpty
            ? fields.values.expand((messages) => messages).join('\n')
            : data['message'] as String? ??
                  'The request could not be completed.',
    };
    throw ApiException(
      message,
      status: response.statusCode,
      fields: fields,
      retryAfter: retry == null ? null : Duration(seconds: retry),
      outcomeMayBeUnknown:
          method != 'GET' &&
          response.statusCode >= 500 &&
          data['code'] != 'provider_unavailable',
    );
  }

  void close() => _client.close();
}
