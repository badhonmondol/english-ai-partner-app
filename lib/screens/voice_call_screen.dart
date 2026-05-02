import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/app_colors.dart';
import '../providers/call_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/maya_avatar.dart';

class VoiceCallScreen extends StatefulWidget {
  const VoiceCallScreen({super.key});

  @override
  State<VoiceCallScreen> createState() => _VoiceCallScreenState();
}

class _VoiceCallScreenState extends State<VoiceCallScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnim;

  Timer? _durationTimer;
  Duration _callDuration = Duration.zero;
  CallProvider? _callProvider;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Start call
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCall();
    });
  }

  void _startCall() async {
    final callProvider = context.read<CallProvider>();
    _callProvider = callProvider;
    final settings = context.read<SettingsProvider>();
    await callProvider.startCall(settings.settings);
    if (!mounted) return;

    // Start duration timer
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _callDuration += const Duration(seconds: 1);
      });
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    _durationTimer?.cancel();
    final callProvider = _callProvider;
    if (callProvider != null) {
      unawaited(callProvider.endCall());
    }
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<SettingsProvider>().accentColor;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Consumer<CallProvider>(
            builder: (context, callProvider, _) {
              return Column(
                children: [
                  // Top bar
                  _buildTopBar(context),

                  const SizedBox(height: 16),

                  // AI Avatar with animations
                  _buildAvatarSection(callProvider, accent),

                  const SizedBox(height: 16),

                  // Status text
                  _buildStatusText(callProvider),

                  const SizedBox(height: 12),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          _buildTranscriptArea(callProvider),
                          if (callProvider.aiResponse.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _buildAiResponseBubble(callProvider.aiResponse),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Wave visualization
                  _buildWaveform(callProvider, accent),

                  const SizedBox(height: 24),

                  // Controls
                  _buildControls(context, callProvider, accent),

                  const SizedBox(height: 24),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              context.read<CallProvider>().endCall();
              Navigator.pop(context);
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.glassBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.textPrimary, size: 18),
            ),
          ),
          const Spacer(),
          Column(
            children: [
              const Text(
                'Voice Call • ${AppStrings.aiName}',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _formatDuration(_callDuration),
                style: const TextStyle(
                  color: AppColors.success,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: AppColors.success.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.circle, color: AppColors.success, size: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarSection(CallProvider callProvider, Color accent) {
    final isListening = callProvider.isListening;
    final isSpeaking = callProvider.isAiSpeaking;
    final isProcessing = callProvider.isProcessing;

    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) {
        double scale = 1.0;
        if (isSpeaking) {
          scale = _pulseAnim.value;
        } else if (isListening) {
          scale = 1.0 + (callProvider.soundLevel * 0.15);
        }

        return Transform.scale(
          scale: scale.clamp(0.85, 1.2),
          child: child,
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow rings
          if (callProvider.isAiSpeaking || callProvider.isListening)
            ...List.generate(3, (i) {
              return AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  return Container(
                    width: 140 + (i * 30).toDouble() + (_pulseAnim.value * 10),
                    height: 140 + (i * 30).toDouble() + (_pulseAnim.value * 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: (callProvider.isAiSpeaking
                                ? accent
                                : AppColors.listening)
                            // ignore: deprecated_member_use
                            .withOpacity(0.3 - (i * 0.08)),
                        width: 1.5,
                      ),
                    ),
                  );
                },
              );
            }),

          MayaAvatar(
            size: 170,
            accent: isProcessing ? AppColors.warning : accent,
            isSpeaking: isSpeaking,
            isListening: isListening,
            isProcessing: isProcessing,
            soundLevel: callProvider.soundLevel,
            animation: _pulseController,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusText(CallProvider callProvider) {
    String status = 'কথা বলো...';
    Color color = AppColors.textSecondary;

    switch (callProvider.callState) {
      case CallState.connecting:
        status = 'সংযোগ হচ্ছে... ⏳';
        color = AppColors.warning;
        break;
      case CallState.ready:
        status = 'মাইক অন আছে, কথা বলো 🎙️';
        color = AppColors.textSecondary;
        break;
      case CallState.listening:
        status = 'শুনছি... 👂';
        color = AppColors.listening;
        break;
      case CallState.processing:
        status = 'ভাবছি... 🤔';
        color = AppColors.warning;
        break;
      case CallState.speaking:
        status = '${AppStrings.aiNameBangla} বলছে... 🗣️';
        color = AppColors.violetLight;
        break;
      default:
        status = 'কথা বলার জন্য ট্যাপ করো 👇';
        color = AppColors.textSecondary;
    }

    return Text(
      status,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: color,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildTranscriptArea(CallProvider callProvider) {
    if (callProvider.currentTranscript.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: AppColors.listening.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        // ignore: deprecated_member_use
        border: Border.all(color: AppColors.listening.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.mic_rounded, color: AppColors.listening, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              callProvider.currentTranscript,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiResponseBubble(String response) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
          bottomLeft: Radius.circular(4),
        ),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: MayaAvatar(size: 32, accent: AppColors.violetPrimary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              response,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform(CallProvider callProvider, Color accent) {
    return SizedBox(
      height: 50,
      child: AnimatedBuilder(
        animation: _waveController,
        builder: (context, _) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(20, (i) {
              double height;
              if (callProvider.isListening) {
                final soundFactor = callProvider.soundLevel;
                height = 8 +
                    (sin(_waveController.value * 2 * pi + (i * 0.5)) *
                        20 *
                        soundFactor);
              } else if (callProvider.isAiSpeaking) {
                height =
                    8 + (sin(_waveController.value * 3 * pi + (i * 0.4)) * 18);
              } else {
                height = 6 + (sin(i * 0.5) * 4);
              }

              height = height.clamp(4, 40).toDouble();

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 3,
                height: height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: callProvider.isListening
                      ? AppColors.listening
                      : callProvider.isAiSpeaking
                          ? accent
                          : AppColors.textHint,
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildControls(
      BuildContext context, CallProvider callProvider, Color accent) {
    final micEnabled = callProvider.isReady || callProvider.isListening;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ControlButton(
          icon: callProvider.autoContinueListening
              ? Icons.hearing_rounded
              : Icons.hearing_disabled_rounded,
          label: callProvider.autoContinueListening ? 'Auto' : 'Manual',
          color: callProvider.autoContinueListening
              ? AppColors.success
              : AppColors.textHint,
          onTap: callProvider.toggleAutoListening,
          size: 56,
        ),

        // Main mic button
        GestureDetector(
          onTap: () {
            if (callProvider.isReady) {
              callProvider.startManualListening();
            } else if (callProvider.isListening) {
              callProvider.stopManualListening();
            }
          },
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: !micEnabled
                    ? [AppColors.textHint, AppColors.textHint]
                    : callProvider.isListening
                        ? [
                            AppColors.listening,
                            AppColors.listening.withValues(alpha: 0.7)
                          ]
                        : [accent, accent.withValues(alpha: 0.7)],
              ),
              boxShadow: [
                BoxShadow(
                  color: (!micEnabled
                          ? AppColors.textHint
                          : callProvider.isListening
                              ? AppColors.listening
                              : accent)
                      // ignore: deprecated_member_use
                      .withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Icon(
              callProvider.isListening
                  ? Icons.stop_rounded
                  : Icons.mic_none_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
        ),

        // End call button
        _ControlButton(
          icon: Icons.call_end_rounded,
          label: 'শেষ',
          color: AppColors.callEnd,
          onTap: () {
            callProvider.endCall();
            Navigator.pop(context);
          },
          size: 56,
          isFilled: true,
        ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final double size;
  final bool isFilled;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    required this.size,
    this.isFilled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              // ignore: deprecated_member_use
              color: isFilled ? color : color.withOpacity(0.15),
              border: isFilled
                  ? null
                  // ignore: deprecated_member_use
                  : Border.all(color: color.withOpacity(0.4)),
            ),
            child: Icon(icon, color: isFilled ? Colors.white : color, size: 26),
          ),
        ),
        const SizedBox(height: 6),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }
}
