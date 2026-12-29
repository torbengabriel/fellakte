import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Set with `--dart-define=API_URL=...`, e.g. to test on a real phone.
/// In the browser it can also be relative: `/` is the server the app came from.
const _configuredUrl = String.fromEnvironment('API_URL');

/// The Android emulator reaches the computer it runs on at 10.0.2.2.
String get _defaultUrl =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android
    ? 'http://10.0.2.2:8080'
    : 'http://localhost:8080';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return ApiClient(
    client,
    Uri.base.resolve(_configuredUrl.isEmpty ? _defaultUrl : _configuredUrl),
  );
});

/// The server answered, but not with success.
class ApiException implements Exception {
  const ApiException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'ApiException: status $statusCode';
}

/// Sends JSON requests to the backend.
class ApiClient {
  const ApiClient(this._client, this._baseUrl);

  static const _timeout = Duration(seconds: 10);

  /// Pictures take longer, above all with a weak mobile connection.
  static const _uploadTimeout = Duration(minutes: 1);
  static const _jsonHeaders = {'Content-Type': 'application/json'};
  static const _fileHeaders = {'Content-Type': 'application/octet-stream'};

  final http.Client _client;
  final Uri _baseUrl;

  Future<Object?> get(String path) => _send(_client.get(resolve(path)));

  /// Returns what the server says about the new record.
  Future<Object?> post(String path, Object body) => _send(
    _client.post(resolve(path), headers: _jsonHeaders, body: jsonEncode(body)),
  );

  Future<void> put(String path, [Object? body]) => _send(
    _client.put(
      resolve(path),
      headers: _jsonHeaders,
      body: body == null ? null : jsonEncode(body),
    ),
  );

  /// Sends a file, not JSON.
  Future<Object?> postBytes(String path, Uint8List bytes) => _send(
    _client.post(resolve(path), headers: _fileHeaders, body: bytes),
    timeout: _uploadTimeout,
  );

  /// Sends a file, not JSON.
  Future<void> putBytes(String path, Uint8List bytes) => _send(
    _client.put(resolve(path), headers: _fileHeaders, body: bytes),
    timeout: _uploadTimeout,
  );

  Future<void> delete(String path) => _send(_client.delete(resolve(path)));

  /// The full address, e.g. to show a picture.
  Uri resolve(String path) => _baseUrl.resolve(path);

  Future<Object?> _send(
    Future<http.Response> request, {
    Duration timeout = _timeout,
  }) async {
    final response = await request.timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode);
    }
    if (response.bodyBytes.isEmpty) {
      return null;
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }
}
