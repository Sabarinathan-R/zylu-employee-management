import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../error/exceptions.dart';

/// Thin HTTP client wrapper handling JSON encoding, timeouts, and Laravel error envelopes.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 12),
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;
  final Duration timeout;

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$baseUrl$normalizedPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    return _send(
      () => _http
          .get(_buildUri(path, queryParameters), headers: _headers)
          .timeout(timeout),
    );
  }

  Future<Map<String, dynamic>> post(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    return _send(
      () => _http
          .post(_buildUri(path), headers: _headers, body: jsonEncode(body))
          .timeout(timeout),
    );
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    return _send(
      () => _http
          .patch(_buildUri(path), headers: _headers, body: jsonEncode(body))
          .timeout(timeout),
    );
  }

  Future<Map<String, dynamic>> delete(String path) async {
    return _send(
      () => _http.delete(_buildUri(path), headers: _headers).timeout(timeout),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request();
      final decoded = _decodeBody(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      throw ApiException(
        message: _extractErrorMessage(decoded, response.statusCode),
        statusCode: response.statusCode,
        fieldErrors: _extractFieldErrors(decoded),
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        message: 'Request timed out. Verify the Laravel backend is running.',
      );
    } on SocketException {
      throw ApiException(
        message:
            'Could not reach server at $baseUrl. Start the Laravel API server and retry.',
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        message: 'Network error communicating with $baseUrl: ${error.message}',
      );
    }
  }

  Map<String, dynamic> _decodeBody(String rawBody) {
    if (rawBody.trim().isEmpty) {
      return const {};
    }
    try {
      final parsed = jsonDecode(rawBody);
      if (parsed is Map<String, dynamic>) {
        return parsed;
      }
      return {'data': parsed};
    } catch (_) {
      return const {};
    }
  }

  String _extractErrorMessage(Map<String, dynamic> body, int statusCode) {
    final message = body['message'];
    if (message is String && message.trim().isNotEmpty) {
      return message;
    }
    return 'Server responded with status $statusCode.';
  }

  Map<String, List<String>> _extractFieldErrors(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is! Map<String, dynamic>) {
      return const {};
    }
    return errors.map((key, value) {
      if (value is List) {
        return MapEntry(key, value.map((e) => e.toString()).toList());
      }
      return MapEntry(key, [value.toString()]);
    });
  }
}
