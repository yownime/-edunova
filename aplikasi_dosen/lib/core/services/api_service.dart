import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  static const _keyToken = 'edunova_token';
  static const _keyUser = 'edunova_user';
  static const _keyBaseUrl = 'edunova_base_url';

  /// URL hosting backend Wasmer yang dipakai langsung oleh APK client
  static const String productionBaseUrl = 'https://edunova-yownime.wasmer.app/api';

  String? _token;
  Map<String, dynamic>? _user;
  String? _customBaseUrl;

  String get defaultBaseUrl {
    if (productionBaseUrl.isNotEmpty) {
      return productionBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  String get baseUrl => (_customBaseUrl != null && _customBaseUrl!.isNotEmpty)
      ? _customBaseUrl!
      : defaultBaseUrl;

  String get serverOrigin => baseUrl.replaceFirst(RegExp(r'/api/?$'), '');

  /// Normalizes attachment/material URLs so legacy localhost/10.0.2.2 or
  /// relative `/files/...` paths resolve against the active backend origin,
  /// and broken dummy `edunova.ac.id` links are ignored.
  String? resolveAssetUrl(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final lower = trimmed.toLowerCase();
    if (lower.contains('edunova.ac.id')) return null;

    if (trimmed.startsWith('/')) {
      return '$serverOrigin$trimmed';
    }

    final parsed = Uri.tryParse(trimmed);
    if (parsed != null && parsed.hasScheme) {
      const legacyHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
      if (legacyHosts.contains(parsed.host)) {
        final origin = Uri.parse(serverOrigin);
        return parsed
            .replace(
              scheme: origin.scheme,
              host: origin.host,
              port: origin.hasPort ? origin.port : null,
            )
            .toString();
      }
      return trimmed;
    }

    return '$serverOrigin/$trimmed';
  }

  String? get token => _token;
  Map<String, dynamic>? get currentUser => _user;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_keyToken);
    _customBaseUrl = prefs.getString(_keyBaseUrl);
    final rawUser = prefs.getString(_keyUser);
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        _user = jsonDecode(rawUser) as Map<String, dynamic>;
      } catch (_) {}
    }
  }

  Future<void> setBaseUrl(String url) async {
    var clean = url.trim();
    if (clean.endsWith('/')) {
      clean = clean.substring(0, clean.length - 1);
    }
    if (clean.isNotEmpty && !clean.endsWith('/api')) {
      clean = '$clean/api';
    }
    _customBaseUrl = clean;
    final prefs = await SharedPreferences.getInstance();
    if (clean.isEmpty) {
      await prefs.remove(_keyBaseUrl);
    } else {
      await prefs.setString(_keyBaseUrl, clean);
    }
  }

  Future<void> saveSession(String token, Map<String, dynamic> user) async {
    _token = token;
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyUser, jsonEncode(user));
  }

  Future<void> clearSession() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUser);
  }

  Map<String, String> _headers({bool jsonBody = true}) {
    final headers = <String, String>{'Accept': 'application/json'};
    if (jsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  dynamic _handleResponse(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = {'message': response.body};
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String msg = 'Permintaan gagal (${response.statusCode})';
    if (decoded is Map<String, dynamic>) {
      if (decoded['message'] != null) {
        msg = decoded['message'].toString();
      }
      if (decoded['errors'] is Map) {
        final firstErr = (decoded['errors'] as Map).values.first;
        if (firstErr is List && firstErr.isNotEmpty) {
          msg = firstErr.first.toString();
        }
      }
    }
    throw ApiException(response.statusCode, msg);
  }

  Future<dynamic> get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final resp = await http
        .get(uri, headers: _headers(jsonBody: false))
        .timeout(const Duration(seconds: 15));
    return _handleResponse(resp);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    final resp = await http
        .post(uri, headers: _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    return _handleResponse(resp);
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$baseUrl$path');
    final resp = await http
        .put(uri, headers: _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    return _handleResponse(resp);
  }

  Future<dynamic> delete(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final resp = await http
        .delete(uri, headers: _headers(jsonBody: false))
        .timeout(const Duration(seconds: 15));
    return _handleResponse(resp);
  }

  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    File? file,
    Uint8List? fileBytes,
    String? fileName,
    String fileField = 'file',
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(_headers(jsonBody: false));
    request.fields.addAll(fields);

    if (fileBytes != null && fileName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(fileField, fileBytes, filename: fileName),
      );
    } else if (file != null) {
      request.files.add(
        await http.MultipartFile.fromPath(fileField, file.path),
      );
    }

    final streamed = await request.send().timeout(const Duration(seconds: 30));
    final resp = await http.Response.fromStream(streamed);
    return _handleResponse(resp);
  }

  Future<Map<String, dynamic>> syncFirebaseUser({
    required String firebaseUid,
    required String email,
    required String name,
    required String role,
    required String authProvider,
    String? fcmToken,
    String? avatarUrl,
  }) async {
    final res = await post('/auth/firebase-sync', {
      'firebase_uid': firebaseUid,
      'email': email,
      'name': name,
      'role': role,
      'auth_provider': authProvider,
      if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
      if (avatarUrl != null && avatarUrl.isNotEmpty) 'avatar_url': avatarUrl,
    });

    final token = res['token'] as String;
    final user = Map<String, dynamic>.from(res['user'] as Map);
    await saveSession(token, user);
    return user;
  }

  Future<Map<String, dynamic>> loginBackend({
    required String email,
    required String password,
    String? fcmToken,
  }) async {
    final res = await post('/login', {
      'email': email,
      'password': password,
      if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
    });
    final token = res['token'] as String;
    final user = Map<String, dynamic>.from(res['user'] as Map);
    await saveSession(token, user);
    return user;
  }

  Future<void> sendFcmToken(String fcmToken) async {
    if (!isLoggedIn || fcmToken.isEmpty) return;
    try {
      await post('/fcm-token', {'fcm_token': fcmToken});
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> refreshUser() async {
    if (!isLoggedIn) return null;
    try {
      final res = await get('/user');
      if (res is Map<String, dynamic>) {
        await saveSession(_token!, res);
        return res;
      }
    } catch (_) {}
    return _user;
  }

  Future<bool> validateSession() async {
    if (!isLoggedIn) return false;
    try {
      final res = await get('/user');
      if (res is Map<String, dynamic>) {
        await saveSession(_token!, res);
        return true;
      }
      return true;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await clearSession();
        return false;
      }
      return true;
    } catch (_) {
      return true;
    }
  }
}
