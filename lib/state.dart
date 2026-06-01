import 'package:flutter/material.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  // Singleton instance
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  // App Toggles
  bool _whatsappEnabled = true;
  bool get whatsappEnabled => _whatsappEnabled;
  set whatsappEnabled(bool val) {
    _whatsappEnabled = val;
    notifyListeners();
  }

  bool _gmailEnabled = true;
  bool get gmailEnabled => _gmailEnabled;
  set gmailEnabled(bool val) {
    _gmailEnabled = val;
    notifyListeners();
  }

  bool _telegramEnabled = true;
  bool get telegramEnabled => _telegramEnabled;
  set telegramEnabled(bool val) {
    _telegramEnabled = val;
    notifyListeners();
  }

  // System Settings
  double _speechRate = 1.0;
  double get speechRate => _speechRate;
  set speechRate(double val) {
    _speechRate = val;
    notifyListeners();
  }

  String _voiceLanguage = "English (India)";
  String get voiceLanguage => _voiceLanguage;
  set voiceLanguage(String val) {
    _voiceLanguage = val;
    notifyListeners();
  }

  int _defaultPopupDuration = 5;
  int get defaultPopupDuration => _defaultPopupDuration;
  set defaultPopupDuration(int val) {
    _defaultPopupDuration = val;
    notifyListeners();
  }

  bool _vibrateOnAlert = true;
  bool get vibrateOnAlert => _vibrateOnAlert;
  set vibrateOnAlert(bool val) {
    _vibrateOnAlert = val;
    notifyListeners();
  }

  bool _repeatSound = true;
  bool get repeatSound => _repeatSound;
  set repeatSound(bool val) {
    _repeatSound = val;
    notifyListeners();
  }

  bool _readOnPopupTap = true;
  bool get readOnPopupTap => _readOnPopupTap;
  set readOnPopupTap(bool val) {
    _readOnPopupTap = val;
    notifyListeners();
  }

  // Rules list
  final List<Rule> _rules = [
    // WhatsApp Rules
    Rule(
      id: 'w1',
      appName: 'WhatsApp',
      ruleName: 'Rahul (Interview)',
      type: 'Contact',
      triggerValue: 'Rahul',
      keywords: ['interview', 'result', 'offer'],
      soundName: 'hero.mp3',
      voiceRead: true,
      isActive: true,
    ),
    Rule(
      id: 'w2',
      appName: 'WhatsApp',
      ruleName: 'Mom ❤️',
      type: 'Contact',
      triggerValue: 'Mom ❤️',
      keywords: ['call me', 'where are you'],
      soundName: 'bell.mp3',
      voiceRead: true,
      isActive: true,
    ),
    Rule(
      id: 'w3',
      appName: 'WhatsApp',
      ruleName: 'Office Group',
      type: 'Contact',
      triggerValue: 'Office Group',
      keywords: ['meeting', 'urgent', 'report'],
      soundName: 'alert_tone.mp3',
      voiceRead: false,
      isActive: true,
    ),
    // Gmail Rules
    Rule(
      id: 'g1',
      appName: 'Gmail',
      ruleName: 'TCS Careers',
      type: 'Keyword',
      triggerValue: 'TCS Careers',
      keywords: ['interview', 'offer', 'test'],
      soundName: 'hero.mp3',
      voiceRead: true,
      isActive: true,
    ),
    Rule(
      id: 'g2',
      appName: 'Gmail',
      ruleName: 'Amazon',
      type: 'Keyword',
      triggerValue: 'Amazon',
      keywords: ['assessment', 'schedule'],
      soundName: 'bell.mp3',
      voiceRead: true,
      isActive: true,
    ),
    Rule(
      id: 'g3',
      appName: 'Gmail',
      ruleName: 'College',
      type: 'Keyword',
      triggerValue: 'College',
      keywords: ['fees', 'exam', 'result'],
      soundName: 'bell.mp3',
      voiceRead: true,
      isActive: true,
    ),
    // Telegram Rules
    Rule(
      id: 't1',
      appName: 'Telegram',
      ruleName: 'Saved Messages',
      type: 'Keyword',
      triggerValue: 'Saved Messages',
      keywords: ['file', 'document', 'imp'],
      soundName: 'notification.wav',
      voiceRead: false,
      isActive: true,
    ),
    Rule(
      id: 't2',
      appName: 'Telegram',
      ruleName: 'Riya',
      type: 'Contact',
      triggerValue: 'Riya',
      keywords: ['call', 'meet', 'important'],
      soundName: 'bell.mp3',
      voiceRead: true,
      isActive: true,
    ),
    Rule(
      id: 't3',
      appName: 'Telegram',
      ruleName: 'Study Group',
      type: 'Contact',
      triggerValue: 'Study Group',
      keywords: ['test', 'exam', 'notes'],
      soundName: 'soft_chime.mp3',
      voiceRead: true,
      isActive: true,
    ),
  ];

  List<Rule> get rules => _rules;

  List<Rule> getRulesForApp(String appName) {
    return _rules.where((r) => r.appName.toLowerCase() == appName.toLowerCase()).toList();
  }

  void addRule(Rule rule) {
    _rules.add(rule);
    notifyListeners();
  }

  void updateRule(Rule updatedRule) {
    int index = _rules.indexWhere((r) => r.id == updatedRule.id);
    if (index != -1) {
      _rules[index] = updatedRule;
      notifyListeners();
    }
  }

  void deleteRule(String id) {
    _rules.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  void toggleRuleActive(String id) {
    int index = _rules.indexWhere((r) => r.id == id);
    if (index != -1) {
      _rules[index] = _rules[index].copyWith(isActive: !_rules[index].isActive);
      notifyListeners();
    }
  }

  // Priority Contacts
  final List<PriorityContact> _priorityContacts = [
    PriorityContact(id: 'pc1', name: 'Mom ❤️', contactInfo: '+91 9876543210', avatarColorValue: 0xFFFF5252),
    PriorityContact(id: 'pc2', name: 'Rahul', contactInfo: '+91 9123456780', avatarColorValue: 0xFF4CAF50),
    PriorityContact(id: 'pc3', name: 'Riya', contactInfo: '+91 9988776655', avatarColorValue: 0xFFE040FB),
    PriorityContact(id: 'pc4', name: 'Boss (Amit)', contactInfo: '+91 9000090000', avatarColorValue: 0xFF2196F3),
  ];

  List<PriorityContact> get priorityContacts => _priorityContacts;

  void addPriorityContact(PriorityContact contact) {
    _priorityContacts.add(contact);
    notifyListeners();
  }

  void deletePriorityContact(String id) {
    _priorityContacts.removeWhere((pc) => pc.id == id);
    notifyListeners();
  }

  // History list
  final List<MatchedNotification> _history = [
    MatchedNotification(
      id: 'h1',
      appName: 'WhatsApp',
      sender: 'Rahul',
      message: 'Interview result came. Check it.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      matchedRuleName: 'Rahul (Interview)',
    ),
    MatchedNotification(
      id: 'h2',
      appName: 'Gmail',
      sender: 'TCS Careers',
      message: 'Your interview is scheduled for next Monday at 10:00 AM.',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      matchedRuleName: 'TCS Careers',
    ),
    MatchedNotification(
      id: 'h3',
      appName: 'Telegram',
      sender: 'Riya',
      message: 'Hey, let\'s meet tomorrow. Let me know when you are free.',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      matchedRuleName: 'Riya',
    ),
    MatchedNotification(
      id: 'h4',
      appName: 'Gmail',
      sender: 'Amazon',
      message: 'Your assessment is live now. Please complete it by tonight.',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      matchedRuleName: 'Amazon',
    ),
    MatchedNotification(
      id: 'h5',
      appName: 'Telegram',
      sender: 'Study Group',
      message: 'Test on Sunday. Be ready! Study chapters 4 and 5.',
      timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
      matchedRuleName: 'Study Group',
    ),
  ];

  List<MatchedNotification> get history => _history;

  void addHistoryItem(MatchedNotification item) {
    _history.insert(0, item);
    notifyListeners();
  }

  // Sound Library list
  final List<SoundItem> _sounds = [
    SoundItem(name: 'hero.mp3', duration: '00:08'),
    SoundItem(name: 'bell.mp3', duration: '00:04'),
    SoundItem(name: 'notification.wav', duration: '00:03'),
    SoundItem(name: 'alert_tone.mp3', duration: '00:06'),
    SoundItem(name: 'soft_chime.mp3', duration: '00:05'),
    SoundItem(name: 'trending.mp3', duration: '00:12'),
  ];

  List<SoundItem> get sounds => _sounds;

  void addSound(SoundItem sound) {
    _sounds.add(sound);
    notifyListeners();
  }
}
