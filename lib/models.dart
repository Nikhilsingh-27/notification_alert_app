class Rule {
  final String id;
  final String appName; // WhatsApp, Gmail, Telegram
  final String ruleName;
  final String type; // Contact or Keyword
  final String triggerValue; // Contact Name / Email Sender
  final List<String> keywords;
  final String soundName;
  final bool voiceRead;
  final bool isActive;

  Rule({
    required this.id,
    required this.appName,
    required this.ruleName,
    required this.type,
    required this.triggerValue,
    required this.keywords,
    required this.soundName,
    this.voiceRead = true,
    this.isActive = true,
  });

  Rule copyWith({
    String? id,
    String? appName,
    String? ruleName,
    String? type,
    String? triggerValue,
    List<String>? keywords,
    String? soundName,
    bool? voiceRead,
    bool? isActive,
  }) {
    return Rule(
      id: id ?? this.id,
      appName: appName ?? this.appName,
      ruleName: ruleName ?? this.ruleName,
      type: type ?? this.type,
      triggerValue: triggerValue ?? this.triggerValue,
      keywords: keywords ?? this.keywords,
      soundName: soundName ?? this.soundName,
      voiceRead: voiceRead ?? this.voiceRead,
      isActive: isActive ?? this.isActive,
    );
  }
}

class PriorityContact {
  final String id;
  final String name;
  final String contactInfo; // phone number or email address
  final int avatarColorValue; // ARGB value for avatar color representation

  PriorityContact({
    required this.id,
    required this.name,
    required this.contactInfo,
    required this.avatarColorValue,
  });
}

class MatchedNotification {
  final String id;
  final String appName;
  final String sender;
  final String message;
  final DateTime timestamp;
  final String matchedRuleName;

  MatchedNotification({
    required this.id,
    required this.appName,
    required this.sender,
    required this.message,
    required this.timestamp,
    required this.matchedRuleName,
  });
}

class SoundItem {
  final String name;
  final String duration;
  final bool isCustom;

  SoundItem({
    required this.name,
    required this.duration,
    this.isCustom = false,
  });
}
