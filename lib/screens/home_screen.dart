import 'package:flutter/material.dart';
import '../theme.dart';
import '../state.dart';
import 'app_customization_screen.dart';
import 'priority_contacts_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'notification_simulator.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState(),
      builder: (context, _) {
        final state = AppState();
        final whatsappRules = state.getRulesForApp('WhatsApp');
        final gmailRules = state.getRulesForApp('Gmail');
        final telegramRules = state.getRulesForApp('Telegram');

        return Scaffold(
          body: Stack(
            children: [
              // Ambient glowing gradients in backgrounds
              Positioned(
                top: -150,
                right: -100,
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withOpacity(0.08),
                  ),
                ),
              ),
              Positioned(
                bottom: -200,
                left: -150,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withOpacity(0.05),
                  ),
                ),
              ),

              // Scrollable Dashboard Body
              SafeArea(
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Header Block
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Smart",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                ShaderMask(
                                  shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
                                  child: const Text(
                                    "Notification Assistant",
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  "Make important messages impossible to miss.",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            // Glowing notification bell
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.border),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.2),
                                    blurRadius: 15,
                                  )
                                ],
                              ),
                              child: const Icon(
                                Icons.notifications_active,
                                color: AppColors.primaryLight,
                                size: 24,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),

                    // Simulator Quick Panel (Extremely cool differentiator!)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF231C3D), Color(0xFF141421)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.1),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.flash_on, color: Colors.amberAccent, size: 20),
                                  const SizedBox(width: 8),
                                  const Text(
                                    "Interactive Runtime Simulator",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const Spacer(),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.purple.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      "TEST UX",
                                      style: TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.bold),
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "Tap one of the buttons below to simulate a notification, hear your custom sound, and test the 'Tap to Read' TTS voice screen!",
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.3),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.whatsapp.withOpacity(0.2),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          side: const BorderSide(color: AppColors.whatsapp, width: 0.8),
                                        ),
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                      ),
                                      onPressed: () {
                                        NotificationSimulator.showSimulatedAlert(
                                          context,
                                          appName: 'WhatsApp',
                                          sender: 'Rahul',
                                          message: 'Interview result came. Check it.',
                                          soundName: 'hero.mp3',
                                          ruleName: 'Rahul (Interview)',
                                        );
                                      },
                                      child: const Text("WhatsApp Test", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.gmail.withOpacity(0.2),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                          side: const BorderSide(color: AppColors.gmail, width: 0.8),
                                        ),
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                      ),
                                      onPressed: () {
                                        NotificationSimulator.showSimulatedAlert(
                                          context,
                                          appName: 'Gmail',
                                          sender: 'TCS Careers',
                                          message: 'Offer Letter is issued. Download the PDF and accept within 3 days.',
                                          soundName: 'hero.mp3',
                                          ruleName: 'TCS Careers',
                                        );
                                      },
                                      child: const Text("Gmail Test", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Section: Select an app to customize
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                        child: Text(
                          "Select an app to customize",
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),

                    // Grouped Supported Apps Container Card (Matches design exactly!)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              _buildAppTile(
                                context: context,
                                appName: 'WhatsApp',
                                icon: Icons.chat_bubble,
                                iconColor: AppColors.whatsapp,
                                rulesCount: whatsappRules.length,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => const AppCustomizationScreen(appName: 'WhatsApp'),
                                    ),
                                  );
                                },
                              ),
                              const Divider(color: AppColors.border, height: 1, thickness: 1),
                              _buildAppTile(
                                context: context,
                                appName: 'Gmail',
                                icon: Icons.mail,
                                iconColor: AppColors.gmail,
                                rulesCount: gmailRules.length,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => const AppCustomizationScreen(appName: 'Gmail'),
                                    ),
                                  );
                                },
                              ),
                              const Divider(color: AppColors.border, height: 1, thickness: 1),
                              _buildAppTile(
                                context: context,
                                appName: 'Telegram',
                                icon: Icons.send,
                                iconColor: AppColors.telegram,
                                rulesCount: telegramRules.length,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => const AppCustomizationScreen(appName: 'Telegram'),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Grid Option menus (Priority, History, Settings)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                        child: Column(
                          children: [
                            _buildNavigationRowCard(
                              context: context,
                              title: "Priority Contacts",
                              subtitle: "Manage important people",
                              icon: Icons.people_alt,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const PriorityContactsScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildNavigationRowCard(
                              context: context,
                              title: "Notification History",
                              subtitle: "View all matched alerts",
                              icon: Icons.history,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const HistoryScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            _buildNavigationRowCard(
                              context: context,
                              title: "Settings",
                              subtitle: "Sound, voice & general",
                              icon: Icons.settings,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const SettingsScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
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

  Widget _buildAppTile({
    required BuildContext context,
    required String appName,
    required IconData icon,
    required Color iconColor,
    required int rulesCount,
    required VoidCallback onTap,
  }) {
    // Custom icon shape matching image specification exactly!
    Widget appIconWidget;
    if (appName == 'Gmail') {
      appIconWidget = Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.mail,
          color: AppColors.gmail,
          size: 20,
        ),
      );
    } else {
      appIconWidget = Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              appIconWidget,
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "$rulesCount ${rulesCount == 1 ? 'rule' : 'rules'} active",
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.textSecondary,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationRowCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2F),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // No arrow_forward_ios chevron on the right side of secondary items as shown in image!
              ],
            ),
          ),
        ),
      ),
    );
  }
}
