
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
    Map<String, String>? query,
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

    final uri = _uri(action).replace(queryParameters: {'action': action, ...?query});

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

  // MEMBER-LED CIRCLES
  Future<List<dynamic>> circles() async => (await _request('circles'))['items'] as List<dynamic>? ?? [];
  Future<void> createCircle({required String name, String description = '', String visibility = 'private'}) async {
    await _request('circle_create', method: 'POST', body: {'name': name, 'description': description, 'visibility': visibility});
  }
  Future<void> joinCircle(int circleId) async {
    await _request('circle_join', method: 'POST', body: {'circle_id': circleId});
  }
  Future<List<dynamic>> circleMessages(int circleId) async {
    final data = await _request('circle_messages', query: {'circle_id': '$circleId'});
    return data['items'] as List<dynamic>? ?? [];
  }
  Future<void> sendCircleMessage(int circleId, String text) async {
    await _request('circle_messages', method: 'POST', body: {'circle_id': circleId, 'body': text});
  }

  // MY SPACE
  Future<List<dynamic>> spaceFeed({String? type}) async {
    final data = await _request('space_feed', query: type == null ? null : {'type': type});
    return data['items'] as List<dynamic>? ?? [];
  }
  Future<void> createSpacePost({required String body, String type = 'story', bool anonymous = false}) async {
    await _request('space_post', method: 'POST', body: {'body': body, 'post_type': type, 'is_anonymous': anonymous});
  }
  Future<void> commentSpacePost(int postId, String body) async {
    await _request('space_comment', method: 'POST', body: {'post_id': postId, 'body': body});
  }
  Future<void> reactSpacePost(int postId) async { await _request('space_react', method: 'POST', body: {'post_id': postId}); }

  // DAILY PULSE
  Future<List<dynamic>> dailyPulseHistory() async => (await _request('daily_pulse'))['items'] as List<dynamic>? ?? [];
  Future<void> saveDailyPulse({required String mood, String note = ''}) async {
    await _request('daily_pulse', method: 'POST', body: {'mood': mood, 'note': note});
  }

  // MEMBER CARE
  Future<void> submitCareRequest({required String category, required String description, String urgency = 'normal', bool anonymous = false}) async {
    await _request('care_request', method: 'POST', body: {'category': category, 'description': description, 'urgency': urgency, 'anonymous': anonymous});
  }

  // GENI / TICO MESSAGE STORAGE (AI reply service is configured separately)
  Future<Map<String, dynamic>> mentorThread(String mentorType) async {
    final data = await _request('mentor_thread', query: {'mentor_type': mentorType});
    return Map<String, dynamic>.from(data['thread'] as Map);
  }
  Future<List<dynamic>> mentorMessages(int threadId) async {
    final data = await _request('mentor_messages', query: {'thread_id': '$threadId'});
    return data['items'] as List<dynamic>? ?? [];
  }
  Future<Map<String, dynamic>> sendMentorMessage(int threadId, String body) async {
    return await _request('mentor_messages', method: 'POST', body: {'thread_id': threadId, 'body': body});
  }

  // PROFESSIONAL PSYCHOLOGISTS
  Future<List<dynamic>> psychologists() async => (await _request('psychologists'))['items'] as List<dynamic>? ?? [];
  Future<void> bookPsychologist({required int psychologistId, required String preferredAt, required String mode, String reason = ''}) async {
    await _request('psychologist_booking', method: 'POST', body: {'psychologist_id': psychologistId, 'preferred_at': preferredAt, 'mode': mode, 'reason': reason});
  }


  // MEMBER AVATAR
  Future<Map<String, dynamic>> avatarProfile() async => Map<String, dynamic>.from((await _request('avatar_profile'))['profile'] as Map);
  Future<void> saveAvatarProfile(Map<String, dynamic> profile) async { await _request('avatar_profile', method: 'POST', body: profile); }

  // JOURNEY & IMPACT
  Future<Map<String, dynamic>> memberJourney() async => await _request('member_journey');
  Future<List<dynamic>> impactProjects() async => (await _request('impact_projects'))['items'] as List<dynamic>? ?? [];
  Future<void> createImpactProject({required String title, required String description, String category = 'Inisiatif', String impactSummary = ''}) async {
    await _request('impact_project', method: 'POST', body: {'title': title, 'description': description, 'category': category, 'impact_summary': impactSummary});
  }

  // AI CARE CHAT
  Future<Map<String, dynamic>> careChatHistory() async => await _request('care_chat');
  Future<Map<String, dynamic>> sendCareChat(int threadId, String body) async => await _request('care_chat', method: 'POST', body: {'thread_id': threadId, 'body': body});

  // PSYCHOLOGY ADMIN
  Future<List<dynamic>> psychologistAdminList() async => (await _request('psychologist_admin_list'))['items'] as List<dynamic>? ?? [];
  Future<void> addPsychologist({required String displayName, required String specialties, required String credentials, required String licenseNumber, String bio = '', String consultationMode = 'online,in_person'}) async {
    await _request('psychologist_admin_add', method: 'POST', body: {'display_name': displayName, 'specialties': specialties, 'credentials': credentials, 'license_number': licenseNumber, 'bio': bio, 'consultation_mode': consultationMode});
  }
  Future<void> verifyPsychologist(int id, bool verified) async { await _request('psychologist_verify', method: 'POST', body: {'psychologist_id': id, 'verified': verified}); }
  Future<List<dynamic>> psychologistBookings() async => (await _request('psychologist_bookings'))['items'] as List<dynamic>? ?? [];
  Future<List<dynamic>> careRequests() async => (await _request('care_requests'))['items'] as List<dynamic>? ?? [];
  Future<void> updateCareRequest(int id, String status) async { await _request('care_request_update', method: 'POST', body: {'request_id': id, 'status': status}); }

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
