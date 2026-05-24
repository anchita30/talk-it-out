import 'dart:convert';

import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../models/backend_models.dart';

class ChatSocketService {
  ChatSocketService._();

  static final ChatSocketService instance = ChatSocketService._();

  StompClient? _client;
  String? _conversationId;

  bool get isConnected => _client?.connected ?? false;

  void connect({
    required String baseHttpUrl,
    required String conversationId,
    required void Function(AppMessage message) onMessage,
    required void Function(String error) onError,
  }) {
    disconnect();

    final wsUrl = _toWebSocketUrl(baseHttpUrl);
    _conversationId = conversationId;

    _client = StompClient(
      config: StompConfig(
        url: '$wsUrl/ws',
        onConnect: (frame) {
          _client?.subscribe(
            destination: '/topic/conversation/$conversationId',
            callback: (frame) {
              final body = frame.body;
              if (body == null || body.isEmpty) {
                return;
              }

              try {
                final raw = jsonDecode(body);
                if (raw is Map<String, dynamic>) {
                  final message = AppMessage(
                    id: '',
                    conversationId: (raw['conversationId'] ?? '').toString(),
                    senderId: (raw['senderId'] ?? '').toString(),
                    content: (raw['content'] ?? '').toString(),
                    sentAt: '',
                  );
                  onMessage(message);
                }
              } catch (e) {
                onError('Invalid socket message: $e');
              }
            },
          );
        },
        onWebSocketError: (dynamic error) {
          onError('$error');
        },
        onStompError: (frame) {
          onError(frame.body ?? 'STOMP error');
        },
      ),
    );

    _client?.activate();
  }

  void sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
  }) {
    if (!isConnected || _conversationId != conversationId) {
      return;
    }

    final payload = jsonEncode({
      'conversationId': conversationId,
      'senderId': senderId,
      'content': content,
    });

    _client?.send(destination: '/app/chat', body: payload);
  }

  void disconnect() {
    _client?.deactivate();
    _client = null;
    _conversationId = null;
  }

  String _toWebSocketUrl(String httpUrl) {
    if (httpUrl.startsWith('https://')) {
      return 'wss://${httpUrl.substring('https://'.length)}';
    }
    if (httpUrl.startsWith('http://')) {
      return 'ws://${httpUrl.substring('http://'.length)}';
    }
    return httpUrl;
  }
}
