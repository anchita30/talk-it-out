class AppSession {
  static final AppSession instance = AppSession._();

  AppSession._();

  String? currentUserId;
  String? currentIntent;
  String? currentMood;
  List<String> currentInterests = [];
}
