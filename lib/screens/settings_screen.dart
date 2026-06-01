import 'package:flutter/material.dart';
import '../theme.dart';
import '../state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _showLanguageSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: AppColors.border, width: 1.5)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.language, color: AppColors.primaryLight),
                    SizedBox(width: 12),
                    Text(
                      "Select Voice Language",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 24),
              _buildLanguageTile("English (India)"),
              _buildLanguageTile("English (United States)"),
              _buildLanguageTile("English (United Kingdom)"),
              _buildLanguageTile("Spanish (Spain)"),
              _buildLanguageTile("French (France)"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLanguageTile(String langName) {
    final state = AppState();
    final isSelected = state.voiceLanguage == langName;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(
        langName,
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.primaryLight) : null,
      onTap: () {
        state.voiceLanguage = langName;
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Voice Language updated to '$langName'")),
        );
      },
    );
  }

  void _showDurationSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: AppColors.border, width: 1.5)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.timer_outlined, color: AppColors.primaryLight),
                    SizedBox(width: 12),
                    Text(
                      "Default Popup Duration",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.border, height: 24),
              _buildDurationTile(3, "3 seconds"),
              _buildDurationTile(5, "5 seconds"),
              _buildDurationTile(10, "10 seconds"),
              _buildDurationTile(15, "15 seconds"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDurationTile(int sec, String label) {
    final state = AppState();
    final isSelected = state.defaultPopupDuration == sec;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.primaryLight) : null,
      onTap: () {
        state.defaultPopupDuration = sec;
        Navigator.of(context).pop();
      },
    );
  }

  void _simulateBatteryLink() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: Row(
            children: [
              const Icon(Icons.battery_alert, color: Colors.amberAccent),
              const SizedBox(width: 10),
              const Text("Battery Optimization"),
            ],
          ),
          content: const Text(
            "To prevent the background NotificationListenerService from being killed by the Android system (especially on Vivo, Xiaomi, Oppo devices),\n\n"
            "Redirecting to System settings to toggle 'Don't Optimize' / 'Allow Background Activity' for this app.",
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              child: const Text("CLOSE", style: TextStyle(color: AppColors.textSecondary)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text("OPEN SETTINGS", style: TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold)),
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Redirecting to System Battery Optimizations Settings...")),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState(),
      builder: (context, _) {
        final state = AppState();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text(
              "Settings",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          body: SafeArea(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                // General Settings Header
                _buildHeader("General"),
                const SizedBox(height: 10),

                // Popup duration click item
                _buildClickSettingTile(
                  title: "Default Popup Duration",
                  value: "${state.defaultPopupDuration} seconds",
                  onTap: _showDurationSelector,
                ),
                const SizedBox(height: 12),

                // Switch vibrate
                _buildSwitchSettingTile(
                  title: "Vibrate on Alert",
                  value: state.vibrateOnAlert,
                  onChanged: (val) => state.vibrateOnAlert = val,
                ),
                const SizedBox(height: 12),

                // Repeat Sound
                _buildSwitchSettingTile(
                  title: "Repeat Sound (Important Alerts)",
                  value: state.repeatSound,
                  onChanged: (val) => state.repeatSound = val,
                ),
                const SizedBox(height: 28),

                // Voice settings header
                _buildHeader("Voice"),
                const SizedBox(height: 10),

                // Voice Language click item
                _buildClickSettingTile(
                  title: "Voice Language",
                  value: state.voiceLanguage,
                  onTap: _showLanguageSelector,
                ),
                const SizedBox(height: 16),

                // Slider speech rate
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Speech Rate",
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            _getSpeechRateLabel(state.speechRate),
                            style: const TextStyle(fontSize: 12, color: AppColors.primaryLight, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.volume_down, color: AppColors.textMuted, size: 16),
                          Expanded(
                            child: Slider(
                              value: state.speechRate,
                              min: 0.5,
                              max: 2.0,
                              divisions: 6,
                              onChanged: (val) {
                                state.speechRate = val;
                              },
                            ),
                          ),
                          const Icon(Icons.volume_up, color: AppColors.textMuted, size: 16),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Read on Popup Tap toggle
                _buildSwitchSettingTile(
                  title: "Read on Popup Tap",
                  value: state.readOnPopupTap,
                  onChanged: (val) => state.readOnPopupTap = val,
                ),
                const SizedBox(height: 28),

                // Other Settings Header
                _buildHeader("Other"),
                const SizedBox(height: 10),

                // Battery Optimization
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                    title: const Text(
                      "Battery Optimization",
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                    ),
                    subtitle: const Text(
                      "Ignore battery optimizations to ensure rules trigger in background.",
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
                    onTap: _simulateBatteryLink,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: AppColors.textSecondary,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildClickSettingTile({
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
          ],
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSwitchSettingTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  String _getSpeechRateLabel(double rate) {
    if (rate < 0.8) return "Slow (${rate.toStringAsFixed(1)}x)";
    if (rate > 1.2) return "Fast (${rate.toStringAsFixed(1)}x)";
    return "Normal (1.0x)";
  }
}
