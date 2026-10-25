import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

typedef JsonMap = Map<String, dynamic>;

abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String value);
  Future<void> clear();
}

class ApiException implements Exception {
  const ApiException(this.status, this.message, [this.errors = const {}]);
  final int status;
  final String message;
  final JsonMap errors;
  @override
  String toString() => errors.isEmpty
      ? message
      : errors.values
          .map((value) => value is List ? value.join(', ') : value.toString())
          .join('\n');
}

String requestId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex =
      bytes.map((value) => value.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

class ApiClient {
  ApiClient({required this.store, HttpClient? transport, Uri? baseUri})
      : transport = transport ?? HttpClient(),
        baseUri = baseUri ??
            Uri.parse(const String.fromEnvironment('API_BASE_URL',
                defaultValue: 'http://127.0.0.1:8000'));
  final TokenStore store;
  final HttpClient transport;
  final Uri baseUri;
  String? _access, _refresh, _flow;
  String locale = 'ru';
  bool hasLocalePreference = false;
  String region = 'UZ';
  JsonMap? user;
  void Function()? onSessionExpired;
  Future<bool>? _refreshing;
  Future<void> _save = Future.value();
  int _generation = 0;
  bool get hasSession => _refresh != null;
  Future<void> restore() async {
    final value = await store.read();
    if (value == null) return;
    try {
      final data = jsonDecode(value) as JsonMap;
      _access = data['access'];
      _refresh = data['refresh'];
      _flow = data['flow'];
      hasLocalePreference =
          data['locale_selected'] as bool? ?? data.containsKey('locale');
      final savedLocale = data['locale'];
      locale = const ['ru', 'uz', 'kk'].contains(savedLocale)
          ? savedLocale as String
          : 'ru';
    } on FormatException {
      await store.clear();
    } on TypeError {
      await store.clear();
    }
  }

  Future<void> _persist() {
    _save = _save.catchError((_) {}).then((_) => store.write(jsonEncode({
          'access': _access,
          'refresh': _refresh,
          'flow': _flow,
          'locale': locale,
          'locale_selected': hasLocalePreference
        })));
    return _save;
  }

  Uri _apiUri(String path) {
    final relative = Uri.parse(path);
    if (relative.hasScheme ||
        relative.hasAuthority ||
        !path.startsWith('/') ||
        relative.pathSegments.contains('..')) {
      throw const ApiException(400, 'Invalid API path.');
    }
    return baseUri.resolve('/api/v1$path');
  }

  Future<JsonMap> _send(String method, String path,
      {JsonMap? data, String? access, String? refreshRequest}) async {
    final uri = _apiUri(path);
    final request = await transport
        .openUrl(method, uri)
        .timeout(const Duration(seconds: 20));
    request.followRedirects = false;
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    request.headers.set('X-Locale', locale);
    request.headers.set('X-Region', region);
    if (access != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $access');
    }
    if (_flow != null) request.headers.set('X-Flow-Token', _flow!);
    if (refreshRequest != null) {
      request.headers.set('X-Refresh-Request', refreshRequest);
    }
    if (data != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(data));
    }
    final response = await request.close().timeout(const Duration(seconds: 30));
    final raw = await utf8.decoder
        .bind(response)
        .join()
        .timeout(const Duration(seconds: 30));
    final flow = response.headers.value('X-Flow-Token');
    if (flow != null) _flow = flow;
    JsonMap payload;
    try {
      payload = raw.isEmpty ? <String, dynamic>{} : jsonDecode(raw) as JsonMap;
    } on FormatException {
      throw ApiException(response.statusCode >= 400 ? response.statusCode : 502,
          'Сервер вернул некорректный ответ.');
    } on TypeError {
      throw const ApiException(502, 'Сервер вернул некорректный ответ.');
    }
    if (response.statusCode >= 400) {
      throw ApiException(
          response.statusCode,
          payload['message']?.toString() ?? 'Request failed.',
          payload['errors'] as JsonMap? ?? {});
    }
    return payload;
  }

  Future<void> _accept(JsonMap data) async {
    if (data['access_token'] != null) {
      _access = data['access_token'];
      _refresh = data['refresh_token'];
    }
    if (data['user'] is Map) {
      user = Map<String, dynamic>.from(data['user']);
      if (!hasLocalePreference &&
          const ['ru', 'uz', 'kk'].contains(user?['locale'])) {
        locale = user!['locale'] as String;
      }
    }
    if (data['region'] is Map) region = data['region']['code'] as String;
    await _persist();
  }

  Future<bool> _rotate() async {
    final refresh = _refresh;
    final generation = _generation;
    if (refresh == null) return false;
    try {
      final payload = await _send('POST', '/auth/refresh',
          data: {'refresh_token': refresh}, refreshRequest: requestId());
      if (_generation != generation) return false;
      await _accept(payload);
      return true;
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
      await clear();
      onSessionExpired?.call();
      return false;
    }
  }

  Future<JsonMap> request(String method, String path,
      {JsonMap? data, bool refresh = true}) async {
    final access = _access;
    final generation = _generation;
    try {
      final payload = await _send(method, path, data: data, access: access);
      if (_generation == generation) await _accept(payload);
      return payload;
    } on ApiException catch (error) {
      if (error.status != 401 || !refresh || _refresh == null) rethrow;
      if (_access == access) {
        final pending = _refreshing ??= _rotate();
        try {
          if (!await pending) rethrow;
        } finally {
          if (identical(_refreshing, pending)) _refreshing = null;
        }
      }
      try {
        final payload = await _send(method, path, data: data, access: _access);
        if (_generation == generation) await _accept(payload);
        return payload;
      } on ApiException catch (retryError) {
        if (retryError.status == 401 && _generation == generation) {
          await clear();
          onSessionExpired?.call();
        }
        rethrow;
      }
    }
  }

  Future<JsonMap> get(String path) => request('GET', path);

  Future<void> saveLocale(String value) async {
    hasLocalePreference = true;
    locale = const ['ru', 'uz', 'kk'].contains(value) ? value : 'ru';
    await _persist();
  }

  Future<JsonMap> login(String phone, String password) =>
      request('POST', '/login',
          data: {'phone': phone, 'password': password}, refresh: false);
  Future<void> clear() async {
    _generation++;
    _access = null;
    _refresh = null;
    _flow = null;
    user = null;
    try {
      await _save;
    } finally {
      await _persist();
    }
  }

  Future<void> logout() async {
    try {
      await request('POST', '/auth/logout',
          data: {'refresh_token': _refresh}, refresh: false);
    } finally {
      await clear();
      onSessionExpired?.call();
    }
  }

  /// Streams a protected file (MITI materials) to [target]. Laravel checks
  /// access on every download; an expired access token is rotated once.
  Future<void> download(String path, File target) async {
    var response = await _openDownload(path, _access);
    if (response.statusCode == 401 && _refresh != null) {
      await response.drain<void>();
      final pending = _refreshing ??= _rotate();
      try {
        if (!await pending) {
          throw const ApiException(401, 'Unauthenticated.');
        }
      } finally {
        if (identical(_refreshing, pending)) _refreshing = null;
      }
      response = await _openDownload(path, _access);
    }
    if (response.statusCode >= 400) {
      final raw = await utf8.decoder.bind(response).join();
      var message = 'Request failed.';
      try {
        message =
            (jsonDecode(raw) as JsonMap)['message']?.toString() ?? message;
      } on Object {
        // Not JSON: keep the generic message.
      }
      throw ApiException(response.statusCode, message);
    }
    try {
      await response.pipe(target.openWrite());
    } catch (_) {
      if (await target.exists()) await target.delete();
      rethrow;
    }
  }

  Future<HttpClientResponse> _openDownload(String path, String? access) async {
    final request = await transport
        .getUrl(_apiUri(path))
        .timeout(const Duration(seconds: 20));
    request.followRedirects = false;
    request.headers.set('X-Locale', locale);
    request.headers.set('X-Region', region);
    if (access != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $access');
    }
    return request.close().timeout(const Duration(seconds: 30));
  }

  void close() => transport.close(force: true);
}
