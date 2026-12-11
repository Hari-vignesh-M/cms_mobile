import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:cms/services/session/session_service.dart';
import 'package:cms/utils/exception/generic_exception.dart';

/// Where the API lives. Pass `--dart-define-from-file=env/staging.json`
/// (or production.json) when running / building. Defaults to staging.
class ApiConfig {
  ApiConfig._();

  static const String _raw = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://cmstest.aastratech.com/',
  );

  /// `https://host/api` (no trailing slash).
  static String get baseUrl {
    final host = _raw.endsWith('/') ? _raw.substring(0, _raw.length - 1) : _raw;
    return host.endsWith('/api') ? host : '$host/api';
  }
}

/// HTTP client for the CMS web API (`{baseUrl}/api/...`).
///
/// - Sends `Authorization: Bearer <accessToken>` from [SessionService].
/// - On a 401 it refreshes the token once (`RefreshToken/refresh-token`),
///   retries the call, and signs the user out if that fails too.
/// - Throws `AppException` subclasses with the server's own `message`.
///
/// Every method returns the decoded JSON body (the web wraps payloads as
/// `{ message, data: ... }`; callers read `['data']`).
class ApiClient {
  ApiClient({
    required SessionService session,
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 30),
  }) : _session = session,
       _http = client ?? http.Client(),
       _base = baseUrl ?? ApiConfig.baseUrl;

  final SessionService _session;
  final http.Client _http;
  final String _base;
  final Duration timeout;

  Future<bool>? _refreshing;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    bool auth = true,
  }) => _send('GET', path, query: query, auth: auth);

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    bool auth = true,
  }) => _send('POST', path, body: body ?? const {}, auth: auth);

  /// Multipart form post (the web sends customer create/update this way).
  Future<Map<String, dynamic>> postForm(
    String path,
    Map<String, String> fields, {
    List<UploadFile> files = const [],
  }) => _send('POST', path, fields: fields, files: files);

  Future<Map<String, dynamic>> put(String path, {Object? body}) =>
      _send('PUT', path, body: body ?? const {});

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool auth = true,
    Map<String, String>? fields,
    List<UploadFile> files = const [],
    bool retried = false,
  }) async {
    final uri = Uri.parse(
      '$_base/$path',
    ).replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    final headers = {
      'Accept': 'application/json',
      'Cache-Control': 'no-store',
      if (auth && _session.accessToken.isNotEmpty)
        'Authorization': 'Bearer ${_session.accessToken}',
    };
    final http.BaseRequest request;
    if (fields != null) {
      request = http.MultipartRequest(method, uri)
        ..headers.addAll(headers)
        ..fields.addAll(fields)
        ..files.addAll([
          for (final u in files)
            await http.MultipartFile.fromPath(
              u.field,
              u.path,
              filename: u.fileName,
            ),
        ]);
    } else {
      final r = http.Request(method, uri)
        ..headers.addAll({...headers, 'Content-Type': 'application/json'});
      if (body != null) r.body = jsonEncode(body);
      request = r;
    }

    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _http.send(request).timeout(timeout),
      );
    } on TimeoutException {
      throw const NetworkException('The server took too long to respond.');
    } on SocketException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    }

    if (res.statusCode == 401 && auth) {
      if (!retried && _session.refreshToken.isNotEmpty && await _refresh()) {
        return _send(
          method,
          path,
          query: query,
          body: body,
          fields: fields,
          files: files,
          auth: auth,
          retried: true,
        );
      }
      await _session.expire();
      throw const UnauthorizedException();
    }

    final json = _decode(res);
    if (res.statusCode >= 200 && res.statusCode < 300) return json;
    throw _errorFor(res.statusCode, json['message'] as String?);
  }

  /// One refresh at a time: concurrent 401s share the same attempt.
  Future<bool> _refresh() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    try {
      final json = await post(
        'RefreshToken/refresh-token',
        body: {'token': _session.refreshToken},
        auth: false,
      );
      final src = json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : json;
      final access = src['accessToken'] as String?;
      final refresh = src['refreshToken'] as String?;
      if (access == null || access.isEmpty || refresh == null) return false;
      await _session.setTokens(access, refresh);
      return true;
    } on AppException {
      return false;
    }
  }

  Map<String, dynamic> _decode(http.Response res) {
    if (res.body.isEmpty) return const {};
    try {
      final v = jsonDecode(utf8.decode(res.bodyBytes));
      return v is Map<String, dynamic> ? v : {'data': v};
    } on FormatException {
      if (res.statusCode >= 200 && res.statusCode < 300) {
        throw const ServerException('Unexpected response from the server.');
      }
      return const {};
    }
  }

  AppException _errorFor(int status, String? message) {
    if (status == 400 || status == 409 || status == 422) {
      return ValidationException(message ?? 'Please check the details.');
    }
    if (status == 401) {
      return UnauthorizedException(
        message ?? 'Incorrect email / phone number or password.',
      );
    }
    if (status == 403) {
      return UnauthorizedException(
        message ?? 'You do not have permission to do this.',
      );
    }
    if (status == 404) {
      return NotFoundException(message ?? 'The record was not found.');
    }
    return status >= 500
        ? ServerException(message ?? 'The server had a problem.')
        : AppException(message ?? 'Something went wrong ($status).');
  }
}

/// A file sent as part of a multipart form (re-read on every attempt, so a
/// token-refresh retry can send it again).
class UploadFile {
  const UploadFile(this.field, this.path, {this.fileName});
  final String field;
  final String path;
  final String? fileName;
}
