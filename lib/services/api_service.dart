
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

class ApiService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'hub_access_token';

  static const Duration _timeout = Duration(seconds: 30);

  static Uri _uri(String action) {
    return Uri.parse(
      '${AppConfig.apiBaseUrl}?action=$action',
    );
  }

  Future<Map<String, dynamic>> _request(
    String action, {
    String method = 'GET',
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (auth) {
      final token = await _storage.read(key: _tokenKey);

      if (token == null || token.isEmpty) {
        throw Exception('Sesi berakhir. Silakan masuk kembali.');
      }

      headers['Authorization'] = 'Bearer $token';
    }

    final uri = _uri(action);

    try {
      late http.Response response;

      if (method == 'POST') {
        response = await http
            .post(
              uri,
              headers: headers,
              body: jsonEncode(body ?? {}),
            )
            .timeout(_timeout);
      } else {
        response = await http
            .get(uri, headers: headers)
            .timeout(_timeout);
      }

      Map<String, dynamic> data;

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is! Map<String, dynamic>) {
          throw const FormatException();
        }

        data = decoded;
      } catch (_) {
        throw Exception(
          'Respons server tidak valid. '
          'HTTP ${response.statusCode}.',
        );
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          data['success'] != true) {
        throw Exception(
          data['message']?.toString() ??
              'Permintaan gagal (${response.statusCode}).',
        );
      }

      return data;
    } on http.ClientException {
      throw Exception(
        'Tidak dapat menghubungi server. '
        'Periksa koneksi internet dan alamat API.',
      );
    } on FormatException {
      throw Exception('Format respons server tidak valid.');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception(
          'Koneksi ke server terlalu lama. Coba kembali.',
        );
      }

      rethrow;
    }
  }

  // PENDAFTARAN MEMBER BARU (tanpa token login)
  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _request(
      'register',
      method: 'POST',
      auth: false,
      body: {
        'full_name': fullName.trim(),
        'email': email.trim().toLowerCase(),
        'phone': phone.trim(),
        'password': password,
      },
    );
  }

  // LOGIN
  Future<Map<String, dynamic>> login(
    String loginId,
    String password,
  ) async {
    // Bersihkan sesi lokal lama sebelum login baru.
    await _storage.delete(key: _tokenKey);

    final data = await _request(
      'login',
      method: 'POST',
      auth: false,
      body: {
        'login_id': loginId.trim(),
        'password': password,
        'device_name': 'GENETIC 4114 Android',
      },
    );

    final token = data['token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Token login tidak diterima.');
    }

    final userData = data['user'];

    if (userData is! Map) {
      throw Exception('Data pengguna dari server tidak valid.');
    }

    await _storage.write(
      key: _tokenKey,
      value: token,
    );

    return Map<String, dynamic>.from(userData);
  }

  // PROFIL PENGGUNA
  Future<Map<String, dynamic>> me() async {
    final data = await _request('me');

    final user = data['user'];

    if (user is! Map) {
      throw Exception('Data profil tidak ditemukan.');
    }

    return Map<String, dynamic>.from(user);
  }

  // DASHBOARD
  Future<Map<String, dynamic>> dashboard() async {
    final data = await _request('dashboard');

    final dashboardData = data['dashboard'];

    if (dashboardData is! Map) {
      throw Exception('Data dashboard tidak tersedia.');
    }

    return Map<String, dynamic>.from(dashboardData);
  }

  // LEARNING
  Future<List<dynamic>> learning() async {
    final data = await _request('learning');

    final items = data['items'];

    if (items == null) return [];

    if (items is! List) {
      throw Exception('Format data pembelajaran tidak valid.');
    }

    return items;
  }

  // KOMUNITAS SAYA
  Future<List<dynamic>> community() async {
    final data = await _request('community');
    final items = data['items'];
    if (items == null) return [];
    if (items is! List) throw Exception('Format data komunitas tidak valid.');
    return items;
  }

  // PELAYANAN
  Future<Map<String, dynamic>> ministry() async {
    final data = await _request('ministry');
    final items = data['items'];
    if (items != null && items is! List) throw Exception('Format data pelayanan tidak valid.');
    return data;
  }

  // LOGOUT
  Future<void> logout() async {
    try {
      await _request(
        'logout',
        method: 'POST',
      );
    } catch (_) {
      // Tetap hapus token lokal meskipun server tidak terjangkau.
    }

    await _storage.delete(key: _tokenKey);
  }

  // CEK TOKEN
  Future<bool> hasToken() async {
    final token = await _storage.read(key: _tokenKey);

    return token != null && token.isNotEmpty;
  }
}
