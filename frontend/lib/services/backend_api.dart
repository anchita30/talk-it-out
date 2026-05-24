import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/backend_models.dart';

class BackendApi {
  BackendApi._();

  static final BackendApi instance = BackendApi._();

  static const String _baseUrl = String.fromEnvironment(
    'BACKEND_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  String get baseUrl => _baseUrl;

  Future<AppUser> createAnonymousUser() async {
    final json = await _getJson('/user/anonymous');
    return AppUser.fromJson(json);
  }

  Future<AppUser> setIntent(String userId, String backendIntent) async {
    final json = await _getJson(
      '/user/setIntent',
      query: {'id': userId, 'intent': backendIntent},
    );
    return AppUser.fromJson(json);
  }

  Future<AppUser> setMood(String userId, String backendMood) async {
    final json = await _getJson(
      '/user/setMood',
      query: {'id': userId, 'mood': backendMood},
    );
    return AppUser.fromJson(json);
  }

  Future<AppUser> addInterest(String userId, String interest) async {
    final json = await _getJson(
      '/user/addInterest',
      query: {'id': userId, 'interest': interest},
    );
    return AppUser.fromJson(json);
  }

  Future<AppUser> findMatch(String userId) async {
    final json = await _getJson('/user/match', query: {'userId': userId});
    return AppUser.fromJson(json);
  }

  Future<AppConversation> createConversation(
    String userAId,
    String userBId,
  ) async {
    final json = await _getJson(
      '/conversation/create',
      query: {'userAId': userAId, 'userBId': userBId},
    );
    return AppConversation.fromJson(json);
  }

  Future<AppConversation> activateConversation(String conversationId) async {
    final json = await _getJson(
      '/conversation/activate',
      query: {'conversationId': conversationId},
    );
    return AppConversation.fromJson(json);
  }

  Future<AppConversation> endConversation(String conversationId) async {
    final json = await _getJson(
      '/conversation/end',
      query: {'conversationId': conversationId},
    );
    return AppConversation.fromJson(json);
  }

  Future<AppConversation> setSparkDuration(
    String conversationId,
    int minutes,
  ) async {
    final json = await _getJson(
      '/conversation/setDuration',
      query: {'conversationId': conversationId, 'minutes': '$minutes'},
    );
    return AppConversation.fromJson(json);
  }

  Future<List<AppMessage>> getMessages(String conversationId) async {
    final json = await _getJson(
      '/message/all',
      query: {'conversationId': conversationId},
    );

    if (json is! List) {
      throw Exception('Unexpected response for message list');
    }

    return json
        .whereType<Map<String, dynamic>>()
        .map(AppMessage.fromJson)
        .toList();
  }

  Future<AppMessage> sendMessage(
    String conversationId,
    String senderId,
    String content,
  ) async {
    final json = await _getJson(
      '/message/send',
      query: {
        'conversationId': conversationId,
        'senderId': senderId,
        'content': content,
      },
    );
    return AppMessage.fromJson(json);
  }

  Future<dynamic> _getJson(String path, {Map<String, String>? query}) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final response = await http.get(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Request failed (${response.statusCode}): ${response.body}',
      );
    }

    if (response.body.isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(response.body);
    return decoded;
  }

  static String mapIntentLabelToBackend(String label) {
    switch (label) {
      case 'Dating':
        return 'DATING';
      case 'Friends':
        return 'FRIENDS';
      case 'Soul Talk':
        return 'SOUL_TALK';
      case '3AM':
        return 'THREE_AM_THOUGHTS';
      case 'Vent Mode':
        return 'VENT_MODE';
      case 'Spark':
        return 'SPARK';
      default:
        return 'UNKNOWN';
    }
  }
}
