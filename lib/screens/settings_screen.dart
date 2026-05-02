// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/settings_model.dart';
import '../providers/settings_provider.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Consumer<SettingsProvider>(
            builder: (context, settings, _) {
              return Column(
                children: [
                  _buildTopBar(context),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      children: [
                        const _SectionLabel(label: 'প্রোফাইল 👤'),
                        _ProfileTile(settings: settings),
                        const SizedBox(height: 24),

                        // AI Persona section
                        const _SectionLabel(label: 'AI ব্যক্তিত্ব 🎭'),
                        _PersonalitySelector(settings: settings),
                        const SizedBox(height: 24),

                        // Theme
                        const _SectionLabel(label: 'থিম কালার 🎨'),
                        _ThemeColorSelector(settings: settings),
                        const SizedBox(height: 24),

                        // Scolding level
                        const _SectionLabel(label: 'বকার মাত্রা 😤'),
                        _ScoldingLevelSelector(settings: settings),
                        const SizedBox(height: 24),

                        // Voice settings
                        const _SectionLabel(label: 'ভয়েস সেটিংস 🔊'),
                        _GlassCard(
                          child: Column(
                            children: [
                              _SliderTile(
                                label: 'কথার গতি',
                                value: settings.speechRate,
                                min: 0.2,
                                max: 1.0,
                                onChanged: (v) => settings.updateSpeechRate(v),
                                icon: Icons.speed_rounded,
                              ),
                              const Divider(color: AppColors.glassBorder),
                              _SliderTile(
                                label: 'কণ্ঠের পিচ',
                                value: settings.speechPitch,
                                min: 0.5,
                                max: 2.0,
                                onChanged: (v) => settings.updateSpeechPitch(v),
                                icon: Icons.tune_rounded,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Toggle settings
                        const _SectionLabel(label: 'অন্যান্য সেটিংস ⚙️'),
                        _GlassCard(
                          child: Column(
                            children: [
                              _SwitchTile(
                                icon: Icons.volume_up_rounded,
                                label: 'সাউন্ড ইফেক্ট',
                                value: settings.soundEffects,
                                onChanged: (v) =>
                                    settings.toggleSoundEffects(v),
                              ),
                              const Divider(color: AppColors.glassBorder),
                              _SwitchTile(
                                icon: Icons.spellcheck_rounded,
                                label: 'গ্রামার সংশোধন দেখাও',
                                value: settings.showCorrections,
                                onChanged: (v) =>
                                    settings.toggleShowCorrections(v),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Reset button
                        _ResetButton(settings: settings),
                        const SizedBox(height: 40),

                        // About
                        _AboutSection(),
                      ],
                    ),
                  ),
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
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
          const SizedBox(width: 16),
          const Text(
            'Settings',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final SettingsProvider settings;

  const _ProfileTile({required this.settings});

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: settings.accentColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.person_rounded, color: settings.accentColor),
        ),
        title: Text(
          settings.settings.displayName,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: const Text(
          'Maya এই নাম ধরে ডাকবে',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          color: AppColors.textHint,
          size: 16,
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: child,
    );
  }
}

class _PersonalitySelector extends StatelessWidget {
  final SettingsProvider settings;
  const _PersonalitySelector({required this.settings});

  @override
  Widget build(BuildContext context) {
    final options = [
      ('বন্ধু 👬', AiPersonality.friend),
      ('গার্লফ্রেন্ড 💕', AiPersonality.girlfriend),
      ('শিক্ষক 📚', AiPersonality.teacher),
    ];

    final accent = settings.accentColor;

    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: options.map((opt) {
            final isSelected = settings.personality == opt.$2;
            return Expanded(
              child: GestureDetector(
                onTap: () => settings.updatePersonality(opt.$2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? accent : AppColors.glassBorder,
                    ),
                  ),
                  child: Text(
                    opt.$1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ThemeColorSelector extends StatelessWidget {
  final SettingsProvider settings;
  const _ThemeColorSelector({required this.settings});

  @override
  Widget build(BuildContext context) {
    final options = [
      ('Violet', ThemeColor.violet, AppColors.violetPrimary),
      ('Blue', ThemeColor.blue, AppColors.bluePrimary),
      ('Pink', ThemeColor.pink, AppColors.pinkPrimary),
    ];

    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: options.map((opt) {
            final isSelected = settings.themeColor == opt.$2;
            return Expanded(
              child: GestureDetector(
                onTap: () => settings.updateThemeColor(opt.$2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  height: 48,
                  decoration: BoxDecoration(
                    color: opt.$3,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              // ignore: duplicate_ignore
                              // ignore: deprecated_member_use
                              color: opt.$3.withOpacity(0.5),
                              blurRadius: 12,
                            )
                          ]
                        : [],
                  ),
                  child: Center(
                    child: isSelected
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 22)
                        : Text(
                            opt.$1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ScoldingLevelSelector extends StatelessWidget {
  final SettingsProvider settings;
  const _ScoldingLevelSelector({required this.settings});

  @override
  Widget build(BuildContext context) {
    final options = [
      ('কম 😇', ScoldingLevel.low),
      ('মাঝারি 😤', ScoldingLevel.medium),
      ('বেশি 🔥', ScoldingLevel.high),
    ];

    final accent = settings.accentColor;

    return _GlassCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: options.map((opt) {
            final isSelected = settings.scoldingLevel == opt.$2;
            return Expanded(
              child: GestureDetector(
                onTap: () => settings.updateScoldingLevel(opt.$2),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    // ignore: duplicate_ignore
                    // ignore: deprecated_member_use
                    color: isSelected
                        ? accent.withOpacity(0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? accent : AppColors.glassBorder,
                    ),
                  ),
                  child: Text(
                    opt.$1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected ? accent : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final IconData icon;

  const _SliderTile({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<SettingsProvider>().accentColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Text(label,
              style:
                  const TextStyle(color: AppColors.textPrimary, fontSize: 15)),
          Expanded(
            child: Slider(
              value: value,
              min: min,
              max: max,
              activeColor: accent,
              inactiveColor: AppColors.glassBorder,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<SettingsProvider>().accentColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 15)),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: accent,
            inactiveTrackColor: AppColors.glassBorder,
          ),
        ],
      ),
    );
  }
}

class _ResetButton extends StatelessWidget {
  final SettingsProvider settings;
  const _ResetButton({required this.settings});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.cardBg,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Reset করবে?',
                style: TextStyle(color: AppColors.textPrimary)),
            content: const Text('সব সেটিংস ডিফল্টে ফিরে যাবে।',
                style: TextStyle(color: AppColors.textSecondary)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('না',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
              TextButton(
                onPressed: () {
                  settings.resetSettings();
                  Navigator.pop(ctx);
                },
                child: const Text('হ্যাঁ, Reset করো',
                    style: TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          // ignore: duplicate_ignore
          // ignore: deprecated_member_use
          color: AppColors.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          // ignore: duplicate_ignore
          // ignore: deprecated_member_use
          border: Border.all(color: AppColors.error.withOpacity(0.3)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restart_alt_rounded, color: AppColors.error, size: 20),
            SizedBox(width: 8),
            Text('সব সেটিংস Reset করো',
                style: TextStyle(
                    color: AppColors.error, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: const Column(
        children: [
          Text('Maya • English Partner',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          Text('v1.0.0 • Powered by Llama Maverick GGUF',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          SizedBox(height: 4),
          Text('তোমার ব্যক্তিগত AI ইংরেজি শিক্ষক',
              style: TextStyle(color: AppColors.textHint, fontSize: 12)),
        ],
      ),
    );
  }
}
