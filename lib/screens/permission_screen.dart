import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../core/constants/app_colors.dart';
import '../providers/settings_provider.dart';
import '../core/utils/permission_handler.dart';
import 'home_screen.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _micGranted = false;
  bool _notifGranted = false;
  bool _isLoading = false;

  final List<_PermItem> _perms = [
    const _PermItem(
      icon: Icons.mic_rounded,
      title: 'Microphone',
      desc: 'কথা বলে ইংরেজি চর্চার জন্য',
      color: AppColors.violetPrimary,
    ),
    const _PermItem(
      icon: Icons.notifications_rounded,
      title: 'Notification',
      desc: 'প্রতিদিনের রিমাইন্ডারের জন্য',
      color: AppColors.pinkPrimary,
    ),
  ];

  Future<void> _requestAllPermissions() async {
    setState(() => _isLoading = true);

    final results = await PermissionHandlerUtil.requestAllPermissions();

    setState(() {
      _micGranted = results['microphone'] ?? false;
      _notifGranted = results['notification'] ?? false;
      _isLoading = false;
    });
  }

  Future<void> _proceed() async {
    final settings = context.read<SettingsProvider>();
    await settings.setPermissionsGranted();
    await settings.setOnboardingComplete();

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allGranted = _micGranted && _notifGranted;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 48),

                // Title
                FadeInDown(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          // ignore: deprecated_member_use
                          color: AppColors.violetPrimary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.lock_open_rounded,
                          color: AppColors.violetLight,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'কিছু অনুমতি\nদরকার! 🙏',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Maya তোমাকে ঠিকমতো সাহায্য করার জন্য এই অনুমতিগুলো দরকার।',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Permission Items
                ...List.generate(_perms.length, (i) {
                  final perm = _perms[i];
                  bool granted = i == 0 ? _micGranted : _notifGranted;

                  return FadeInLeft(
                    delay: Duration(milliseconds: 200 * i),
                    child: _PermissionCard(
                      item: perm,
                      isGranted: granted,
                    ),
                  );
                }),

                const Spacer(),

                // Button
                FadeInUp(
                  delay: const Duration(milliseconds: 600),
                  child: Column(
                    children: [
                      if (!allGranted)
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed:
                                _isLoading ? null : _requestAllPermissions,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.violetPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'সব অনুমতি দাও 🔓',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: TextButton(
                          onPressed: _proceed,
                          style: TextButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: const BorderSide(
                                  color: AppColors.glassBorder),
                            ),
                          ),
                          child: Text(
                            allGranted ? 'শুরু করো! 🚀' : 'এখনই না, পরে দেব',
                            style: TextStyle(
                              color: allGranted
                                  ? AppColors.violetLight
                                  : AppColors.textSecondary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PermItem {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;

  const _PermItem({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
  });
}

class _PermissionCard extends StatelessWidget {
  final _PermItem item;
  final bool isGranted;

  const _PermissionCard({required this.item, required this.isGranted});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isGranted
              // ignore: deprecated_member_use
              ? AppColors.success.withOpacity(0.5)
              : AppColors.glassBorder,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: item.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(item.icon, color: item.color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.desc,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isGranted ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: isGranted ? AppColors.success : AppColors.textHint,
            size: 24,
          ),
        ],
      ),
    );
  }
}
