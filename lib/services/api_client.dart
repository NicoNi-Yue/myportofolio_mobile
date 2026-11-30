
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/config.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/education.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> get _headers => const {
        'Accept': 'application/json',
      };

  Map<String, String> _authHeaders(String token) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      };

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }

  // PROJECT

  Future<List<Project>> getProjects() async {
    final response = await _client.get(
      _uri('/api/v1/projects/'),
      headers: _headers,
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as List<dynamic>;

    return decoded
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Project> getProject(String id) async {
    final response = await _client.get(
      _uri('/api/v1/projects/$id/'),
      headers: _headers,
    );

    _ensureSuccess(response);

    return Project.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Project> createProject(
    Project project, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/projects/'),
      headers: _authHeaders(token),
      body: jsonEncode(project.toJson()),
    );

    _ensureSuccess(response);

    return Project.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  // EXPERIENCE

  Future<List<Experience>> getExperiences() async {
    final response = await _client.get(
      _uri('/api/v1/experiences/'),
      headers: _headers,
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as List<dynamic>;

    return decoded
        .map((item) => Experience.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Experience> getExperience(String id) async {
    final response = await _client.get(
      _uri('/api/v1/experiences/$id/'),
      headers: _headers,
    );

    _ensureSuccess(response);

    return Experience.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Experience> createExperience(
    Experience experience, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/experiences/'),
      headers: _authHeaders(token),
      body: jsonEncode(experience.toJson()),
    );

    _ensureSuccess(response);

    return Experience.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  // EDUCATION

  Future<List<Education>> getEducations() async {
    final response = await _client.get(
      _uri('/api/v1/education/'),
      headers: _headers,
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as List<dynamic>;

    return decoded
        .map((item) => Education.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Education> getEducation(String id) async {
    final response = await _client.get(
      _uri('/api/v1/education/$id/'),
      headers: _headers,
    );

    _ensureSuccess(response);

    return Education.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Education> createEducation(
    Education education, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/education/'),
      headers: _authHeaders(token),
      body: jsonEncode(education.toJson()),
    );

    _ensureSuccess(response);

    return Education.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  // AUTHENTICATION

  Future<String> obtainToken(String username, String password) async {
    final response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    _ensureSuccess(response);

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;

    return decoded['token'] as String;
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: _authHeaders(token),
    );

    _ensureSuccess(response);
  }

  void close() {
    _client.close();
  }
}
