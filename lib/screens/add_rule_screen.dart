import 'package:flutter/material.dart';
import '../theme.dart';
import '../models.dart';
import '../state.dart';
import '../services/sound_service.dart';
import 'sound_library_screen.dart';

class AddRuleScreen extends StatefulWidget {
  final String appName;

  const AddRuleScreen({
    super.key,
    required this.appName,
  });

  @override
  State<AddRuleScreen> createState() => _AddRuleScreenState();
}

class _AddRuleScreenState extends State<AddRuleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ruleNameController = TextEditingController();
  final _keywordController = TextEditingController();

  String _selectedType = 'Contact'; // Contact or Keyword
  String _selectedContact = 'Rahul';
  List<String> _keywords = [];
  String _selectedSound = 'hero.mp3';
  bool _voiceRead = true;

  @override
  void initState() {
    super.initState();
    // Default names based on chosen apps
    if (widget.appName == 'Gmail') {
      _selectedType = 'Keyword';
      _ruleNameController.text = 'TCS Careers';
      _keywords = ['interview', 'offer', 'test'];
    } else if (widget.appName == 'Telegram') {
      _ruleNameController.text = 'Riya Alert';
      _selectedContact = 'Riya';
    } else {
      _ruleNameController.text = 'Rahul (Interview)';
      _selectedContact = 'Rahul';
      _keywords = ['interview', 'result', 'offer'];
    }
  }

  @override
  void dispose() {
    _ruleNameController.dispose();
    _keywordController.dispose();
    super.dispose();
  }

  void _addKeywordChip() {
    final text = _keywordController.text.trim();
    if (text.isNotEmpty && !_keywords.contains(text)) {
      setState(() {
        _keywords.add(text.toLowerCase());
        _keywordController.clear();
      });
    }
  }

  void _removeKeywordChip(String keyword) {
    setState(() {
      _keywords.remove(keyword);
    });
  }

  void _saveRule() {
    if (_formKey.currentState!.validate()) {
      final newRule = Rule(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        appName: widget.appName,
        ruleName: _ruleNameController.text.trim(),
        type: _selectedType,
        triggerValue: _selectedType == 'Contact' ? _selectedContact : '',
        keywords: _keywords,
        soundName: _selectedSound,
        voiceRead: _voiceRead,
        isActive: true,
      );

      AppState().addRule(newRule);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Rule '${newRule.ruleName}' created successfully!"),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState();
    final contactsList = state.priorityContacts.map((c) => c.name).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Add Rule",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: AppColors.primaryLight),
            onPressed: _saveRule,
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            children: [
              // Rule Name Textfield
              const Text(
                "Rule Name",
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _ruleNameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Enter rule name (e.g. Rahul Alert)",
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return "Please enter a rule name";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Choose Type Tab
              const Text(
                "Choose Type",
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildTypeTabButton('Contact', Icons.person_outline),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTypeTabButton('Keyword', Icons.key_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Conditional Settings: Contact Selector
              if (_selectedType == 'Contact') ...[
                const Text(
                  "Select Contact",
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: contactsList.contains(_selectedContact) ? _selectedContact : contactsList.first,
                      dropdownColor: AppColors.surface,
                      isExpanded: true,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      icon: const Icon(Icons.arrow_drop_down, color: AppColors.textSecondary),
                      items: contactsList.map((contact) {
                        return DropdownMenuItem<String>(
                          value: contact,
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 10,
                                backgroundColor: AppColors.primary.withOpacity(0.3),
                                child: Text(contact[0], style: const TextStyle(fontSize: 8, color: Colors.white)),
                              ),
                              const SizedBox(width: 8),
                              Text(contact),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedContact = val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Keywords setup (both types can utilize keywords context or required for Keywords)
              Text(
                _selectedType == 'Keyword' ? "Keywords (Required)" : "Keywords (Optional)",
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _keywordController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: "Add keyword (e.g. urgent, offer)",
                      ),
                      onSubmitted: (_) => _addKeywordChip(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: _addKeywordChip,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Chips Area
              if (_keywords.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _keywords.map((kw) {
                    return Chip(
                      label: Text(kw, style: const TextStyle(color: Colors.white, fontSize: 13)),
                      backgroundColor: AppColors.surfaceLight,
                      deleteIcon: const Icon(Icons.close, size: 14, color: AppColors.textSecondary),
                      onDeleted: () => _removeKeywordChip(kw),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: AppColors.border),
                      ),
                    );
                  }).toList(),
                )
              else
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    "No keywords added. Alerts will trigger for any message from this contact.",
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 28),

              // Sound selector block
              const Text(
                "Choose Sound",
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.music_note, color: AppColors.primaryLight, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Trigger Ringtone",
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _selectedSound,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                          )
                        ],
                      ),
                    ),
                    // Play simulator
                    IconButton(
                      icon: const Icon(Icons.play_circle_fill, color: AppColors.primaryLight, size: 28),
                      onPressed: () {
                        _playDemoSound(context, _selectedSound);
                      },
                    ),
                    // Selector arrow button
                    IconButton(
                      icon: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      onPressed: () async {
                        final chosenSound = await Navigator.of(context).push<String>(
                          MaterialPageRoute(
                            builder: (context) => const SoundLibraryScreen(),
                          ),
                        );
                        if (chosenSound != null) {
                          setState(() {
                            _selectedSound = chosenSound;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Voice read toggle card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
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
                          const Text(
                            "Voice Read",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "On popup tap readout",
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          )
                        ],
                      ),
                    ),
                    Switch(
                      value: _voiceRead,
                      onChanged: (val) {
                        setState(() => _voiceRead = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              // Save Rule CTA
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _saveRule,
                  child: const Text(
                    "Save Rule",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeTabButton(String typeName, IconData icon) {
    final isSelected = _selectedType == typeName;
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primary.withOpacity(0.12) : AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() {
              _selectedType = typeName;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected ? AppColors.primaryLight : AppColors.textSecondary,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  typeName,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _playDemoSound(BuildContext context, String soundName) {
    SoundService().playSound(soundName);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.volume_up, color: Colors.greenAccent),
            const SizedBox(width: 8),
            Text("Playing synthesised chime: '$soundName'"),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
