import 'package:flutter/material.dart';
import '../theme.dart';
import '../models.dart';
import '../state.dart';
import '../services/sound_service.dart';

class SoundLibraryScreen extends StatefulWidget {
  final String? currentlySelected;

  const SoundLibraryScreen({
    super.key,
    this.currentlySelected,
  });

  @override
  State<SoundLibraryScreen> createState() => _SoundLibraryScreenState();
}

class _SoundLibraryScreenState extends State<SoundLibraryScreen> {
  String _selectedTab = 'All Sounds';
  String? _selectedSoundName;
  String? _playingSoundName;

  @override
  void initState() {
    super.initState();
    _selectedSoundName = widget.currentlySelected ?? 'hero.mp3';
  }

  void _triggerPlaySound(String soundName) {
    setState(() {
      if (_playingSoundName == soundName) {
        _playingSoundName = null; // stop
      } else {
        _playingSoundName = soundName; // play
      }
    });

    if (_playingSoundName != null) {
      SoundService().playSound(soundName);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.volume_up, color: Colors.greenAccent),
              const SizedBox(width: 8),
              Text("Synthesizing audio preview: '$soundName'..."),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      // Auto stop simulation after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _playingSoundName == soundName) {
          setState(() {
            _playingSoundName = null;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppState(),
      builder: (context, _) {
        final state = AppState();
        List<SoundItem> listToDisplay = state.sounds;
        if (_selectedTab == 'My Sounds') {
          listToDisplay = state.sounds.where((s) => s.isCustom).toList();
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(_selectedSoundName),
            ),
            title: const Text(
              "Sound Library",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {},
              )
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Horizontal category selector
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    children: ['All Sounds', 'My Sounds'].map((tabName) {
                      final isSelected = _selectedTab == tabName;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: ChoiceChip(
                          label: Text(
                            tabName,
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
                                _selectedTab = tabName;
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
                
                const SizedBox(height: 16),

                // Sound list
                Expanded(
                  child: listToDisplay.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.music_off_outlined, color: AppColors.textMuted, size: 54),
                              const SizedBox(height: 16),
                              const Text(
                                "No custom sounds uploaded yet",
                                style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Tap 'Add Custom Sound' at the bottom to upload.",
                                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: listToDisplay.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final sound = listToDisplay[index];
                            final isSelected = _selectedSoundName == sound.name;
                            final isPlaying = _playingSoundName == sound.name;

                            return Container(
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary.withOpacity(0.08) : AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: isSelected ? AppColors.primary : AppColors.border),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isSelected ? AppColors.primary.withOpacity(0.2) : Colors.white10,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isPlaying ? Icons.volume_up : Icons.music_note,
                                    color: isSelected ? AppColors.primaryLight : Colors.white70,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  sound.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                                ),
                                subtitle: Text(
                                  "Duration: ${sound.duration}",
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                                        color: AppColors.primaryLight,
                                        size: 28,
                                      ),
                                      onPressed: () {
                                        _triggerPlaySound(sound.name);
                                      },
                                    ),
                                    if (isSelected)
                                      const Icon(Icons.check_circle, color: AppColors.success, size: 20)
                                    else
                                      IconButton(
                                        icon: const Icon(Icons.radio_button_off, color: AppColors.textMuted, size: 20),
                                        onPressed: () {
                                          setState(() {
                                            _selectedSoundName = sound.name;
                                          });
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),

                // Add custom sound button
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.add, color: AppColors.primaryLight),
                      label: const Text(
                        "Add Custom Sound",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      onPressed: () async {
                        final addedSound = await Navigator.of(context).push<SoundItem>(
                          MaterialPageRoute(
                            builder: (context) => const AddCustomSoundScreen(),
                          ),
                        );
                        if (addedSound != null) {
                          state.addSound(addedSound);
                          setState(() {
                            _selectedSoundName = addedSound.name;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Screen 12 - Add Custom Sound Screen (Simulated Uplinks)
class AddCustomSoundScreen extends StatefulWidget {
  const AddCustomSoundScreen({super.key});

  @override
  State<AddCustomSoundScreen> createState() => _AddCustomSoundScreenState();
}

class _AddCustomSoundScreenState extends State<AddCustomSoundScreen> {
  bool _isFileUploaded = false;
  String _uploadedFileName = 'ironman.mp3';
  String _uploadedFileDuration = '01:16';
  bool _isPlaying = false;

  void _simulateFileUpload() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Simulating system file picker... Select sound file.")),
    );
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isFileUploaded = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Add Custom Sound",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              
              // Upload box
              if (!_isFileUploaded)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: _simulateFileUpload,
                          child: Container(
                            width: 250,
                            height: 250,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 2, style: BorderStyle.none),
                              // Simulate dashed borders using a custom box decorations or double line
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.1),
                                  blurRadius: 20,
                                )
                              ]
                            ),
                            alignment: Alignment.center,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.cloud_upload_outlined, color: AppColors.primaryLight, size: 64),
                                const SizedBox(height: 16),
                                const Text(
                                  "Tap to upload sound file",
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "Upload mp3, wav, m4a formats",
                                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        const InfoRowItem(Icons.info_outline, "Supported formats: mp3, wav, m4a"),
                        const SizedBox(height: 10),
                        const InfoRowItem(Icons.storage, "Max file size: 10MB"),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Uploaded file preview card
                        Container(
                          padding: const EdgeInsets.all(24),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.music_video_outlined, color: AppColors.primaryLight, size: 40),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                _uploadedFileName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Duration: $_uploadedFileDuration",
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                              ),
                              const SizedBox(height: 24),
                              // Audio Wave visualizer representation (static or slightly animating if playing)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(15, (index) {
                                  double ht = (10 + (index % 4 * 12)).toDouble();
                                  if (!_isPlaying) ht = 6;
                                  return Container(
                                    width: 3,
                                    height: ht,
                                    margin: const EdgeInsets.symmetric(horizontal: 2),
                                    decoration: BoxDecoration(
                                      color: _isPlaying ? AppColors.primaryLight : AppColors.textMuted,
                                      borderRadius: BorderRadius.circular(1.5),
                                    ),
                                  );
                                }),
                              ),
                              const SizedBox(height: 24),
                              // Action playback buttons
                              IconButton(
                                icon: Icon(
                                  _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                                  color: AppColors.primaryLight,
                                  size: 54,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPlaying = !_isPlaying;
                                  });
                                  if (_isPlaying) {
                                    SoundService().playSound('trending.mp3');
                                    Future.delayed(const Duration(seconds: 3), () {
                                      if (mounted) {
                                        setState(() => _isPlaying = false);
                                      }
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                        
                        // Use this sound CTA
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
                            onPressed: () {
                              final soundItem = SoundItem(
                                name: _uploadedFileName,
                                duration: _uploadedFileDuration,
                                isCustom: true,
                              );
                              Navigator.of(context).pop(soundItem);
                            },
                            child: const Text(
                              "Use This Sound",
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          child: const Text("Re-upload File", style: TextStyle(color: AppColors.textSecondary)),
                          onPressed: () {
                            setState(() {
                              _isFileUploaded = false;
                              _isPlaying = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class InfoRowItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const InfoRowItem(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: AppColors.textMuted, size: 14),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }
}
