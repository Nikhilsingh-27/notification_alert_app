import 'package:flutter/material.dart';
import '../theme.dart';
import '../models.dart';
import '../state.dart';
import 'add_rule_screen.dart';

class AppCustomizationScreen extends StatelessWidget {
  final String appName;

  const AppCustomizationScreen({
    super.key,
    required this.appName,
  });

  @override
  Widget build(BuildContext context) {
    Color appColor;
    IconData appIcon;
    String tipText;

    switch (appName.toLowerCase()) {
      case 'whatsapp':
        appColor = AppColors.whatsapp;
        appIcon = Icons.chat_bubble;
        tipText = "mute WhatsApp's default sound.";
        break;
      case 'gmail':
        appColor = AppColors.gmail;
        appIcon = Icons.mail;
        tipText = "turn off Gmail's default notification sound for best experience.";
        break;
      case 'telegram':
        appColor = AppColors.telegram;
        appIcon = Icons.send;
        tipText = "make sure Telegram notifications are allowed.";
        break;
      default:
        appColor = AppColors.primary;
        appIcon = Icons.notifications;
        tipText = "configure original application sounds.";
    }

    return AnimatedBuilder(
      animation: AppState(),
      builder: (context, _) {
        final state = AppState();
        final rules = state.getRulesForApp(appName);
        
        bool isEnabled;
        if (appName.toLowerCase() == 'whatsapp') {
          isEnabled = state.whatsappEnabled;
        } else if (appName.toLowerCase() == 'gmail') {
          isEnabled = state.gmailEnabled;
        } else {
          isEnabled = state.telegramEnabled;
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: appColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(appIcon, color: appColor, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  appName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
          ),
          body: Stack(
            children: [
              // Bottom sheet scrolling body
              SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.all(24),
                        children: [
                          // Master Toggle Card
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Enable Smart Alerts",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "For $appName notifications",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: isEnabled,
                                  onChanged: (val) {
                                    if (appName.toLowerCase() == 'whatsapp') {
                                      state.whatsappEnabled = val;
                                    } else if (appName.toLowerCase() == 'gmail') {
                                      state.gmailEnabled = val;
                                    } else {
                                      state.telegramEnabled = val;
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // How it works card (If WhatsApp/Gmail)
                          if (appName.toLowerCase() == 'whatsapp') ...[
                            _buildInfoCard(
                              context,
                              "How it works?",
                              "We will detect messages and alert you with custom sound & popup.",
                              Icons.info_outline,
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Header Your Rules + Add Rule Button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Your Rules",
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  backgroundColor: AppColors.primary.withOpacity(0.12),
                                  foregroundColor: AppColors.primaryLight,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                ),
                                icon: const Icon(Icons.add, size: 16),
                                label: const Text("Add Rule", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => AddRuleScreen(appName: appName),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Rules list
                          if (rules.isEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              alignment: Alignment.center,
                              child: Column(
                                children: [
                                  Icon(Icons.rule_folder_outlined, color: AppColors.textMuted, size: 48),
                                  const SizedBox(height: 16),
                                  const Text(
                                    "No rules created yet",
                                    style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    "Tap 'Add Rule' to customize an alert.",
                                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: rules.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final rule = rules[index];
                                return _buildRuleItemCard(context, rule, state);
                              },
                            ),

                          const SizedBox(height: 32),

                          // Tips card (Mute Original Sound)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1428),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.lightbulb_outline, color: Colors.purpleAccent, size: 20),
                                    const SizedBox(width: 8),
                                    const Text(
                                      "Tips",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "For best experience, $tipText",
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                InkWell(
                                  onTap: () {
                                    _simulateDeepLink(context, appName);
                                  },
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.black26,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      "Open $appName Settings",
                                      style: const TextStyle(
                                        color: AppColors.primaryLight,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(BuildContext context, String title, String body, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRuleItemCard(BuildContext context, Rule rule, AppState state) {
    String ruleTriggerText;
    if (rule.type == 'Contact') {
      ruleTriggerText = "Contact: ${rule.triggerValue}";
    } else {
      ruleTriggerText = "Keywords: ${rule.keywords.join(', ')}";
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Dismissible(
          key: Key(rule.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: AppColors.danger.withOpacity(0.2),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: AppColors.danger),
          ),
          onDismissed: (direction) {
            state.deleteRule(rule.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Deleted rule '${rule.ruleName}'")),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar representation or glow icon
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications,
                    color: AppColors.primaryLight,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                // Rule name details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rule.ruleName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ruleTriggerText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.music_note, color: AppColors.textMuted, size: 12),
                          const SizedBox(width: 4),
                          Text(
                            rule.soundName,
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          )
                        ],
                      )
                    ],
                  ),
                ),
                // Toggle status
                Switch(
                  value: rule.isActive,
                  onChanged: (val) {
                    state.toggleRuleActive(rule.id);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _simulateDeepLink(BuildContext context, String appName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Row(
            children: [
              const Icon(Icons.phonelink_setup, color: AppColors.primaryLight),
              const SizedBox(width: 8),
              const Text("Deep Link Triggered"),
            ],
          ),
          content: Text(
            "Redirecting to Android Notification Settings to customize default channels for $appName.\n\n"
            "This guides users to mute original application sounds so only the Smart Notification Assistant alerts play!",
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          actions: [
            TextButton(
              child: const Text("OK", style: TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        );
      },
    );
  }
}
