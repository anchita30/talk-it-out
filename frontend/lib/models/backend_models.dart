class AppUser {
  final String id;
  final String anonymousName;
  final String intent;
  final String mood;

  const AppUser({
    required this.id,
    required this.anonymousName,
    required this.intent,
    required this.mood,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['id'] ?? '').toString(),
      anonymousName: (json['anonymousName'] ?? '').toString(),
      intent: (json['intent'] ?? '').toString(),
      mood: (json['mood'] ?? '').toString(),
    );
  }
}

class AppConversation {
  final String id;
  final String userAId;
  final String userBId;
  final String intent;
  final String status;
  final int? durationMinutes;

  const AppConversation({
    required this.id,
    required this.userAId,
    required this.userBId,
    required this.intent,
    required this.status,
    required this.durationMinutes,
  });

  factory AppConversation.fromJson(Map<String, dynamic> json) {
    final rawDuration = json['durationMinutes'];
    return AppConversation(
      id: (json['id'] ?? '').toString(),
      userAId: (json['userAId'] ?? '').toString(),
      userBId: (json['userBId'] ?? '').toString(),
      intent: (json['intent'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      durationMinutes: rawDuration is int
          ? rawDuration
          : int.tryParse('$rawDuration'),
    );
  }
}

class AppMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final String sentAt;

  const AppMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.sentAt,
  });

  factory AppMessage.fromJson(Map<String, dynamic> json) {
    return AppMessage(
      id: (json['id'] ?? '').toString(),
      conversationId: (json['conversationId'] ?? '').toString(),
      senderId: (json['senderId'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      sentAt: (json['sentAt'] ?? '').toString(),
    );
  }
}
