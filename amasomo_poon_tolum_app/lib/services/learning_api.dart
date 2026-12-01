import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/vocab_entry.dart';
import '../models/learner_profile.dart';

const _apiBase = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://vmi2848672.contaboserver.net/amassoma',
);

class LearningApi {
  const LearningApi();

  Future<List<VocabEntry>> fetchVocabulary() async {
    final results = await Future.wait([
      _fetch('/dictionary?skip=0&limit=200', 'words'),
      _fetch('/api/learning/vocabulary?skip=0&limit=200', 'items'),
    ]);
    return results.expand((e) => e).toList(growable: false);
  }

  Future<List<VocabEntry>> _fetch(String path, String key) async {
    final uri = Uri.parse('$_apiBase$path');
    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) return [];
    final payload = jsonDecode(utf8.decode(res.bodyBytes));
    if (payload is! Map || payload[key] is! List) return [];
    return (payload[key] as List)
        .whereType<Map<String, dynamic>>()
        .map(VocabEntry.fromJson)
        .where((e) => e.id.isNotEmpty && e.word.isNotEmpty)
        .toList(growable: false);
  }

  Uri audioUri(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Uri.parse(path);
    }
    final base = Uri.parse(_apiBase);
    final basePath = base.path.replaceFirst(RegExp(r'/$'), '');
    final assetPath = path.startsWith('/') ? path : '/$path';
    if (basePath.isNotEmpty && !assetPath.startsWith('$basePath/')) {
      return base.resolve('$basePath$assetPath');
    }
    return base.resolve(assetPath);
  }

  // --- Auth & Profile ---

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<bool> login(String username, String password) async {
    final uri = Uri.parse('$_apiBase/token');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': username, 'password': password},
    );
    if (res.statusCode == 200) {
      final payload = jsonDecode(res.body);
      final token = payload['access_token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      await prefs.setString('username', username);
      return true;
    }
    return false;
  }

  Future<bool> register(String username, String email, String password) async {
    final uri = Uri.parse('$_apiBase/users/');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
      }),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return await login(username, password);
    }
    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('username');
  }

  Future<LearnerProfile?> getProfile() async {
    final token = await getToken();
    if (token == null) return null;

    final uri = Uri.parse('$_apiBase/api/learning/profile');
    final res = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
    });

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final prefs = await SharedPreferences.getInstance();
      final savedUsername = prefs.getString('username');
      if (savedUsername != null) {
        data['name'] = savedUsername;
      }
      return LearnerProfile.fromJson(data);
    }
    return null;
  }

  Future<bool> updateProfile(LearnerProfile profile) async {
    final token = await getToken();
    if (token == null) return false;

    final uri = Uri.parse('$_apiBase/api/learning/profile');
    final res = await http.put(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(profile.toJson()),
    );
    return res.statusCode == 200;
  }
}
