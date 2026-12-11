import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiService {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'hub_access_token';
  static Uri _uri(String action) => Uri.parse('${AppConfig.apiBaseUrl}?action=$action');

  Future<Map<String, dynamic>> _request(String action, {String method = 'GET', Map<String, dynamic>? body, bool auth = true}) async {
    final headers = <String, String>{'Accept': 'application/json', 'Content-Type': 'application/json'};
    if (auth) {
      final token = await _storage.read(key: _tokenKey);
      if (token == null || token.isEmpty) throw Exception('Sesi berakhir. Silakan masuk kembali.');
      headers['Authorization'] = 'Bearer $token';
    }
    final uri = _uri(action);
    late http.Response response;
    if (method == 'POST') {
      response = await http.post(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(const Duration(seconds: 25));
    } else {
      response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 25));
    }
    Map<String, dynamic> data;
    try { data = jsonDecode(response.body) as Map<String, dynamic>; }
    catch (_) { throw Exception('Respons server tidak valid (${response.statusCode}). Periksa API HUB.'); }
    if (response.statusCode < 200 || response.statusCode >= 300 || data['success'] != true) {
      throw Exception(data['message'] ?? 'Permintaan gagal (${response.statusCode}).');
    }
    return data;
  }

  Future<Map<String, dynamic>> login(String loginId, String password) async {
    final data = await _request('login', method: 'POST', auth: false, body: {'login_id': loginId.trim(), 'password': password});
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) throw Exception('Token login tidak diterima.');
    await _storage.write(key: _tokenKey, value: token);
    return Map<String, dynamic>.from(data['user'] as Map);
  }

  Future<Map<String, dynamic>> me() async => Map<String, dynamic>.from((await _request('me'))['user'] as Map);
  Future<Map<String, dynamic>> dashboard() async => Map<String, dynamic>.from((await _request('dashboard'))['dashboard'] as Map);
  Future<List<dynamic>> learning() async => List<dynamic>.from((await _request('learning'))['items'] as List? ?? []);
  Future<void> logout() async { try { await _request('logout', method: 'POST'); } catch (_) {} await _storage.delete(key: _tokenKey); }
  Future<bool> hasToken() async => (await _storage.read(key: _tokenKey))?.isNotEmpty == true;
}
