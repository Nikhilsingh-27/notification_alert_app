import 'package:flutter/material.dart';
import '../theme.dart';
import '../models.dart';
import '../state.dart';
import 'notification_simulator.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState(),
      builder: (context, _) {
        final state = AppState();
        
        // Filter rules
        List<MatchedNotification> filteredHistory = state.history;
        if (_selectedFilter != 'All') {
          filteredHistory = state.history.where((item) => item.appName.toLowerCase() == _selectedFilter.toLowerCase()).toList();
        }

        // Split into Today / Yesterday groups
        final List<MatchedNotification> todayItems = [];
        final List<MatchedNotification> yesterdayItems = [];
        final List<MatchedNotification> olderItems = [];

        final now = DateTime.now();
        final todayDate = DateTime(now.year, now.month, now.day);
        final yesterdayDate = todayDate.subtract(const Duration(days: 1));

        for (var item in filteredHistory) {
          final itemDate = DateTime(item.timestamp.year, item.timestamp.month, item.timestamp.day);
          if (itemDate == todayDate) {
            todayItems.add(item);
          } else if (itemDate == yesterdayDate) {
            yesterdayItems.add(item);
          } else {
            olderItems.add(item);
          }
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text(
              "Notification History",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Horizontal filter chips
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: ['All', 'WhatsApp', 'Gmail', 'Telegram'].map((filterName) {
                        final isSelected = _selectedFilter == filterName;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: ChoiceChip(
                            label: Text(
                              filterName,
                              style: TextStyle(
                                color: isSelected ? Colors.white : AppColors.textSecondary,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() {
                                  _selectedFilter = filterName;
                                });
                              }
                            },
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: isSelected ? Colors.transparent : AppColors.border),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),

                // History Scroll Area
                Expanded(
                  child: filteredHistory.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.history_toggle_off, color: AppColors.textMuted, size: 54),
                              const SizedBox(height: 16),
                              const Text(
                                "No matched notifications yet",
                                style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Trigger a test notification to see logs here.",
                                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          children: [
                            if (todayItems.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  "Today",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: todayItems.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) => _buildHistoryCard(context, todayItems[index]),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (yesterdayItems.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  "Yesterday",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: yesterdayItems.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) => _buildHistoryCard(context, yesterdayItems[index]),
                              ),
                              const SizedBox(height: 12),
                            ],
                            if (olderItems.isNotEmpty) ...[
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  "Older Notifications",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: olderItems.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) => _buildHistoryCard(context, olderItems[index]),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoryCard(BuildContext context, MatchedNotification item) {
    Color appColor;
    IconData appIcon;

    switch (item.appName.toLowerCase()) {
      case 'whatsapp':
        appColor = AppColors.whatsapp;
        appIcon = Icons.chat_bubble;
        break;
      case 'gmail':
        appColor = AppColors.gmail;
        appIcon = Icons.mail;
        break;
      case 'telegram':
        appColor = AppColors.telegram;
        appIcon = Icons.send;
        break;
      default:
        appColor = AppColors.primary;
        appIcon = Icons.notifications;
    }

    final hour = item.timestamp.hour % 12 == 0 ? 12 : item.timestamp.hour % 12;
    final minute = item.timestamp.minute.toString().padLeft(2, '0');
    final ampm = item.timestamp.hour >= 12 ? 'PM' : 'AM';
    final formattedTime = "$hour:$minute $ampm";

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
          onTap: () {
            // High fidelity popup simulation readout direct from log tapping!
            Navigator.of(context).push(
              PageRouteBuilder(
                opaque: false,
                pageBuilder: (context, _, __) => ReadingVoiceScreen(
                  appName: item.appName,
                  sender: item.sender,
                  message: item.message,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App Logo
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: appColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(appIcon, color: appColor, size: 18),
                ),
                const SizedBox(width: 14),
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.sender,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            formattedTime,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.rule, size: 10, color: AppColors.primaryLight),
                                const SizedBox(width: 4),
                                Text(
                                  "Rule: ${item.matchedRuleName}",
                                  style: const TextStyle(fontSize: 9, color: AppColors.primaryLight, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Icon(Icons.mic, size: 12, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          const Text("Tap to play readout", style: TextStyle(fontSize: 10, color: AppColors.textMuted))
                        ],
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
