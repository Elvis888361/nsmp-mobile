import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiError implements Exception {
  final int status;
  final String code, message;
  final bool network;
  ApiError(this.status, this.code, this.message, {this.network = false});
  @override
  String toString() => message;
}

String _defaultBase() {
  const env = String.fromEnvironment('API_URL');
  if (env.isNotEmpty) return env;
  // Android emulators reach the host machine at 10.0.2.2.
  try {
    if (Platform.isAndroid) return 'http://10.0.2.2:8000';
  } catch (_) {}
  return 'http://localhost:8000';
}

class Api {
  Api._();
  static final Api i = Api._();
  final String base = _defaultBase();
  final _store = const FlutterSecureStorage();
  String? _access;
  void Function()? onSignedOut;
  Future<bool>? _refreshing;

  Future<bool> loadTokens() async {
    _access = await _store.read(key: 'access');
    return (await _store.read(key: 'refresh')) != null;
  }

  Future<void> saveTokens(String access, [String? refresh]) async {
    _access = access;
    await _store.write(key: 'access', value: access);
    if (refresh != null) await _store.write(key: 'refresh', value: refresh);
  }

  Future<void> clear() async {
    _access = null;
    await _store.delete(key: 'access');
    await _store.delete(key: 'refresh');
    await (await SharedPreferences.getInstance()).clear();
  }

  Future<bool> _refresh() => _refreshing ??= () async {
        try {
          final r = await _store.read(key: 'refresh');
          if (r == null) return false;
          final res = await http.post(Uri.parse('$base/api/v1/auth/token/refresh'),
              headers: {'Content-Type': 'application/json'}, body: jsonEncode({'refresh': r}));
          if (res.statusCode != 200) return false;
          final j = jsonDecode(res.body);
          await saveTokens(j['access'], j['refresh']);
          return true;
        } catch (_) {
          return false;
        } finally {
          Timer.run(() => _refreshing = null);
        }
      }();

  Future<dynamic> request(String method, String path, {Object? body, bool auth = true, bool retry = true}) async {
    http.Response res;
    try {
      final req = http.Request(method, Uri.parse('$base/api/v1$path'))
        ..headers['Content-Type'] = 'application/json'
        ..headers['Accept'] = 'application/json';
      if (auth && _access != null) req.headers['Authorization'] = 'Bearer $_access';
      if (body != null) req.body = jsonEncode(body);
      res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 15)));
    } catch (_) {
      throw ApiError(0, 'network', 'No connection. Showing the last data we have.', network: true);
    }
    if (res.statusCode == 401 && auth && retry) {
      if (await _refresh()) return request(method, path, body: body, auth: auth, retry: false);
      await clear();
      onSignedOut?.call();
    }
    final json = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
    if (res.statusCode >= 400) {
      throw ApiError(res.statusCode, json is Map ? (json['code'] ?? 'error') : 'error',
          json is Map ? (json['title'] ?? 'Something went wrong. Please try again.') : 'Something went wrong. Please try again.');
    }
    return json;
  }

  Future<dynamic> get(String path) => request('GET', path);
  Future<dynamic> post(String path, {Object? body, bool auth = true}) => request('POST', path, body: body, auth: auth);

  /// GET with an offline fallback: the last good answer lives on the device, so the app opens with data in a dead zone.
  Future<dynamic> cachedGet(String path) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final data = await get(path);
      prefs.setString('c:$path', jsonEncode(data));
      return data;
    } on ApiError catch (e) {
      final raw = prefs.getString('c:$path');
      if (e.network && raw != null) return jsonDecode(raw);
      rethrow;
    }
  }
}
