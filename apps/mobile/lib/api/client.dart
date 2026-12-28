import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'token_store.dart';

/// An error returned by the Maalem API.
///
/// Every API error has the same JSON shape, so the app localises messages from
/// the stable [code] instead of showing the English [detail].
class ApiException implements Exception {
  ApiException(this.status, this.code, this.detail, [this.fields = const {}]);

  /// A network failure: the API could not be reached.
  ApiException.network(Object cause) : status = 0, code = 'network_error', detail = cause.toString(), fields = const {};

  final int status;
  final String code;
  final String detail;

  /// Field name -> message, for validation errors.
  final Map<String, String> fields;

  bool get isUnauthorized => status == 401;

  @override
  String toString() => 'ApiException($status, $code, $detail)';
}

/// Low-level JSON client for `/api/v1`.
///
/// It adds the bearer token and `Accept-Language` header, and refreshes an
/// expired access token once, transparently, before giving up.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.tokens,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
  }) : baseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl,
       _http = httpClient ?? http.Client();

  final String baseUrl;
  final TokenStore tokens;
  final Duration timeout;
  final http.Client _http;

  /// Language sent with every request (`fr`, `ar`, `en` or `es`).
  String language = 'fr';

  /// Called when the session can no longer be refreshed (signed out elsewhere).
  void Function()? onSessionExpired;

  Future<String?>? _refreshing;

  Uri uri(String path, [Map<String, Object?>? query]) {
    final params = <String, String>{
      for (final entry in (query ?? const {}).entries)
        if (entry.value != null && entry.value.toString().isNotEmpty) entry.key: entry.value.toString(),
    };
    return Uri.parse('$baseUrl/api/v1$path').replace(queryParameters: params.isEmpty ? null : params);
  }

  Future<dynamic> get(String path, {Map<String, Object?>? query}) => _send('GET', uri(path, query));

  Future<dynamic> post(String path, {Object? body}) => _send('POST', uri(path), body: body);

  Future<dynamic> put(String path, {Object? body}) => _send('PUT', uri(path), body: body);

  Future<dynamic> patch(String path, {Object? body}) => _send('PATCH', uri(path), body: body);

  Future<dynamic> delete(String path) => _send('DELETE', uri(path));

  /// Upload one file as `multipart/form-data`.
  Future<dynamic> upload(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
    Map<String, String> fields = const {},
  }) {
    return _send(
      'POST',
      uri(path),
      multipart: (request) {
        request.fields.addAll(fields);
        request.files.add(http.MultipartFile.fromBytes(field, bytes, filename: filename));
      },
    );
  }

  Future<dynamic> _send(
    String method,
    Uri url, {
    Object? body,
    void Function(http.MultipartRequest)? multipart,
    bool retried = false,
  }) async {
    final pair = await tokens.read();
    http.BaseRequest request;
    if (multipart != null) {
      final m = http.MultipartRequest(method, url);
      multipart(m);
      request = m;
    } else {
      final r = http.Request(method, url);
      if (body != null) {
        r.headers['content-type'] = 'application/json';
        r.body = jsonEncode(body);
      }
      request = r;
    }
    // The API never redirects. Following one could take the token to another server.
    request.followRedirects = false;
    request.headers['accept'] = 'application/json';
    request.headers['accept-language'] = language;
    if (pair != null) request.headers['authorization'] = 'Bearer ${pair.accessToken}';

    final http.Response response;
    try {
      // The time is for the whole answer: a connection can also stall halfway. Pictures get longer.
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(multipart == null ? timeout : timeout * 3);
    } on TimeoutException catch (e) {
      throw ApiException.network(e);
    } on http.ClientException catch (e) {
      throw ApiException.network(e);
    }

    if (response.statusCode == 401 && pair != null && !retried) {
      final fresh = await _refresh(pair.refreshToken);
      if (fresh != null) {
        return _send(method, url, body: body, multipart: multipart, retried: true);
      }
    }
    return _decode(response);
  }

  /// Refresh the tokens once, even when several requests fail at the same time.
  ///
  /// Null when the API refused, which ends the session. Throws when it could not answer.
  Future<String?> _refresh(String refreshToken) {
    return _refreshing ??= () async {
      try {
        final response = await _http
            .post(
              uri('/auth/refresh'),
              headers: {'content-type': 'application/json', 'accept': 'application/json'},
              body: jsonEncode({'refresh_token': refreshToken}),
            )
            .timeout(timeout);
        // Only a refusal ends the session. A server that is busy or in trouble says nothing about it.
        if (response.statusCode >= 500 || response.statusCode == 429) {
          throw ApiException(response.statusCode, 'unknown_error', 'The session could not be refreshed');
        }
        if (response.statusCode != 200) {
          await tokens.clear();
          onSessionExpired?.call();
          return null;
        }
        final data = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final pair = TokenPair.fromJson(data);
        await tokens.write(pair);
        return pair.accessToken;
      } on ApiException {
        rethrow;
      } on Exception catch (e) {
        throw ApiException.network(e);
      } finally {
        _refreshing = null;
      }
    }();
  }

  dynamic _decode(http.Response response) {
    final text = utf8.decode(response.bodyBytes);
    final dynamic data = text.isEmpty ? null : _tryJson(text);
    if (response.statusCode >= 200 && response.statusCode < 300) return data;
    if (data is Map<String, dynamic>) {
      final fields = <String, String>{};
      for (final error in (data['errors'] as List<dynamic>? ?? const [])) {
        if (error is Map<String, dynamic>) {
          final messages = (error['messages'] as List<dynamic>? ?? const []).join(' ');
          fields['${error['field']}'] = messages;
        }
      }
      throw ApiException(response.statusCode, '${data['code'] ?? 'unknown_error'}', '${data['detail'] ?? ''}', fields);
    }
    throw ApiException(response.statusCode, 'unknown_error', text);
  }

  static dynamic _tryJson(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  void close() => _http.close();
}
