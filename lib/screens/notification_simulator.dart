import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../models.dart';
import '../state.dart';
import '../services/sound_service.dart';

class NotificationSimulator {
  static void showSimulatedAlert(BuildContext context, {
    required String appName,
    required String sender,
    required String message,
    required String soundName,
    required String ruleName,
  }) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: false,
        pageBuilder: (context, _, __) {
          return SimulatedLockScreen(
            appName: appName,
            sender: sender,
            message: message,
            soundName: soundName,
            ruleName: ruleName,
          );
        },
      ),
    );
  }
}

class SimulatedLockScreen extends StatefulWidget {
  final String appName;
  final String sender;
  final String message;
  final String soundName;
  final String ruleName;

  const SimulatedLockScreen({
    super.key,
    required this.appName,
    required this.sender,
    required this.message,
    required this.soundName,
    required this.ruleName,
  });

  @override
  State<SimulatedLockScreen> createState() => _SimulatedLockScreenState();
}

class _SimulatedLockScreenState extends State<SimulatedLockScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  bool _soundPlaying = true;
  Timer? _soundTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();

    // Simulate custom sound alert
    SoundService().playSound(widget.soundName);
    _soundTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (!_soundPlaying) {
        timer.cancel();
      } else {
        SoundService().playSound(widget.soundName);
      }
    });

    // Automatically record this match in history!
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppState().addHistoryItem(
        MatchedNotification(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          appName: widget.appName,
          sender: widget.sender,
          message: widget.message,
          timestamp: DateTime.now(),
          matchedRuleName: widget.ruleName,
        ),
      );
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _soundTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    
    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.85),
      body: Stack(
        children: [
          // Background Gradient Wallpaper (Beautiful Lockscreen mock)
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1A0B2E),
                    Color(0xFF09090E),
                    Color(0xFF0F1B2E),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Opacity(
                opacity: 0.15,
                child: CustomPaint(
                  painter: GridPainter(),
                ),
              ),
            ),
          ),

          // Neon Glow Ambient circles
          Positioned(
            top: media.size.height * 0.15,
            left: media.size.width * 0.1,
            right: media.size.width * 0.1,
            child: Container(
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.12),
                    blurRadius: 100,
                    spreadRadius: 20,
                  )
                ]
              ),
            ),
          ),

          // Clock and Date Header
          Positioned(
            top: media.size.height * 0.15,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  const Text(
                    "9:25",
                    style: TextStyle(
                      fontSize: 82,
                      fontWeight: FontWeight.w100,
                      color: Colors.white,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Monday, 20 May",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.8),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Sound play notification bar indicator (glowing)
          if (_soundPlaying)
            Positioned(
              top: 50,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.music_note, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      "Playing alert sound: ${widget.soundName}",
                      style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.greenAccent),
                    )
                  ],
                ),
              ),
            ),

          // Close button lock screen
          Positioned(
            top: 50,
            right: 20,
            child: IconButton(
              icon: Icon(Icons.close, color: Colors.white.withOpacity(0.5)),
              onPressed: () {
                setState(() => _soundPlaying = false);
                Navigator.of(context).pop();
              },
            ),
          ),

          // Bottom Lock Screen Notification Popup
          Positioned(
            bottom: media.size.height * 0.12,
            left: 24,
            right: 24,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic)),
                child: GestureDetector(
                  onTap: () {
                    setState(() => _soundPlaying = false);
                    Navigator.of(context).pushReplacement(
                      PageRouteBuilder(
                        opaque: false,
                        pageBuilder: (context, _, __) => ReadingVoiceScreen(
                          appName: widget.appName,
                          sender: widget.sender,
                          message: widget.message,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF151522).withOpacity(0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF2C2C3E), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.15),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                // Glowing application dot / mini icon
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: _getAppColor(widget.appName).withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _getAppIcon(widget.appName),
                                    color: _getAppColor(widget.appName),
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  widget.appName == "Gmail" ? "Smart Mail Notifier" : "Smart Notifier",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    color: Colors.white,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  "Now",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.4),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Important message from ${widget.sender}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.message,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Glowing CTA
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.mic, color: Colors.white, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    "TAP TO READ ALOUD",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getAppColor(String appName) {
    switch (appName.toLowerCase()) {
      case 'whatsapp': return AppColors.whatsapp;
      case 'gmail': return AppColors.gmail;
      case 'telegram': return AppColors.telegram;
      default: return AppColors.primary;
    }
  }

  IconData _getAppIcon(String appName) {
    switch (appName.toLowerCase()) {
      case 'whatsapp': return Icons.chat_bubble;
      case 'gmail': return Icons.mail;
      case 'telegram': return Icons.send;
      default: return Icons.notifications;
    }
  }
}

// Grid painter to draw clean cyber-tech lock screen lines
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1.0;

    const double step = 40.0;
    for (double i = 0; i < size.width; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += step) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Screen 10 - Reading on Tap (Voice Read Screen with Waveform)
class ReadingVoiceScreen extends StatefulWidget {
  final String appName;
  final String sender;
  final String message;

  const ReadingVoiceScreen({
    super.key,
    required this.appName,
    required this.sender,
    required this.message,
  });

  @override
  State<ReadingVoiceScreen> createState() => _ReadingVoiceScreenState();
}

class _ReadingVoiceScreenState extends State<ReadingVoiceScreen> with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  final List<double> _waveValues = List.generate(24, (index) => 0.1);
  Timer? _timer;
  int _speakStep = 0;
  String _captionText = "";
  final List<String> _speakWords = [];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat(reverse: true);

    _speakWords.addAll("${widget.sender} says: ${widget.message}".split(" "));
    _captionText = "";
    
    // Play real Speech Synthesis!
    SoundService().speak("${widget.sender} says: ${widget.message}");

    // Simulated speech synthesizer timeline
    _timer = Timer.periodic(const Duration(milliseconds: 350), (timer) {
      if (_speakStep < _speakWords.length) {
        setState(() {
          _captionText += "${_speakWords[_speakStep]} ";
          _speakStep++;
          
          // Animate waveform values randomly while speaking
          for (int i = 0; i < _waveValues.length; i++) {
            _waveValues[i] = 0.2 + (i % 3 * 0.25) + (i % 2 == 0 ? 0.3 : 0.0);
          }
        });
      } else {
        // Reset wave heights back to baseline
        setState(() {
          for (int i = 0; i < _waveValues.length; i++) {
            _waveValues[i] = 0.08;
          }
        });
        timer.cancel();
        
        // Auto navigate out after speaking finished
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    SoundService().stopSpeech();
    _waveController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.92),
      body: Stack(
        children: [
          // Close button
          Positioned(
            top: 50,
            right: 24,
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white10,
                ),
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ),

          // Central wave visualizer and text panel
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.assistant_navigation, color: AppColors.primaryLight, size: 18),
                        const SizedBox(width: 8),
                        const Text(
                          "SMART VOICE READOUT",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Avatar displaying sender initial
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withOpacity(0.2),
                      border: Border.all(color: AppColors.primaryLight, width: 2.0),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.2),
                          blurRadius: 30,
                        )
                      ]
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.sender.isNotEmpty ? widget.sender[0].toUpperCase() : 'N',
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.sender,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Reading from ${widget.appName}...",
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 60),

                  // Animated neon voice waveform (gorgeous heights)
                  Container(
                    height: 100,
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_waveValues.length, (index) {
                        return AnimatedBuilder(
                          animation: _waveController,
                          builder: (context, child) {
                            double dynamicHeight = _waveValues[index] * 80;
                            // Add micro fluctuations
                            if (_speakStep < _speakWords.length) {
                              dynamicHeight += (index % 2 == 0 ? 5 : -5) * _waveController.value;
                            }
                            if (dynamicHeight < 6) dynamicHeight = 6;
                            
                            return Container(
                              width: 4,
                              height: dynamicHeight,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.primaryLight.withOpacity(0.8),
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 4,
                                  )
                                ]
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Synthesized subtitle block (Real-time printed captions)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    constraints: const BoxConstraints(minHeight: 100, maxWidth: 350),
                    child: Text(
                      _captionText.isEmpty ? "Preparing Voice..." : _captionText.trim(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Simulated Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.replay_10, color: Colors.white54, size: 28),
                        onPressed: () {
                          // Sim replay
                          setState(() {
                            _speakStep = 0;
                            _captionText = "";
                            _timer?.cancel();
                            _timer = Timer.periodic(const Duration(milliseconds: 350), (t) {
                              if (_speakStep < _speakWords.length) {
                                setState(() {
                                  _captionText += "${_speakWords[_speakStep]} ";
                                  _speakStep++;
                                  for (int i = 0; i < _waveValues.length; i++) {
                                    _waveValues[i] = 0.2 + (i % 3 * 0.25) + (i % 2 == 0 ? 0.3 : 0.0);
                                  }
                                });
                              } else {
                                setState(() {
                                  for (int i = 0; i < _waveValues.length; i++) {
                                    _waveValues[i] = 0.08;
                                  }
                                });
                                t.cancel();
                              }
                            });
                          });
                        },
                      ),
                      const SizedBox(width: 24),
                      Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                        child: IconButton(
                          padding: const EdgeInsets.all(12),
                          icon: Icon(
                            _speakStep < _speakWords.length ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 32,
                          ),
                          onPressed: () {
                            if (_speakStep < _speakWords.length) {
                              // pause
                              _timer?.cancel();
                              setState(() {
                                _speakStep = _speakWords.length; // mock pause complete
                                for (int i = 0; i < _waveValues.length; i++) {
                                  _waveValues[i] = 0.08;
                                }
                              });
                            } else {
                              // play from start
                              setState(() {
                                _speakStep = 0;
                                _captionText = "";
                                _timer?.cancel();
                              });
                              _timer = Timer.periodic(const Duration(milliseconds: 350), (t) {
                                if (_speakStep < _speakWords.length) {
                                  setState(() {
                                    _captionText += "${_speakWords[_speakStep]} ";
                                    _speakStep++;
                                    for (int i = 0; i < _waveValues.length; i++) {
                                      _waveValues[i] = 0.2 + (i % 3 * 0.25) + (i % 2 == 0 ? 0.3 : 0.0);
                                    }
                                  });
                                } else {
                                  setState(() {
                                    for (int i = 0; i < _waveValues.length; i++) {
                                      _waveValues[i] = 0.08;
                                    }
                                  });
                                  t.cancel();
                                }
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 24),
                      IconButton(
                        icon: const Icon(Icons.volume_up, color: Colors.white, size: 28),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
