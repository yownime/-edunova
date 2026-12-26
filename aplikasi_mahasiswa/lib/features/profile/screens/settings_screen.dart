import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/google_auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/screens/login_screen.dart';
import '../../notifikasi/screens/notifikasi_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationEnabled = true;
  String _selectedLanguage = 'Indonesia';

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Konfirmasi Keluar',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: AppColors.onboardingTitle,
          ),
        ),
        content: Text(
          'Apakah Anda yakin ingin keluar dari akun ini?',
          style: GoogleFonts.plusJakartaSans(
            color: AppColors.onboardingSubtitle,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                color: AppColors.onboardingSubtitle,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await ApiService.instance.post('/logout', {});
              } catch (_) {}
              await ApiService.instance.clearSession();
              await GoogleAuthService.instance.signOut();
              if (!mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Keluar',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.onboardingBgTop,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.onboardingGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),

                // Header: Back Arrow + "Pengaturan"
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.onboardingTitle,
                        size: 24,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Pengaturan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // 1. Notifikasi (with Switch + tap to open inbox)
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const NotifikasiMahasiswaScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 10.0,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.buttonPrimary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.notifications_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Notifikasi',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onboardingTitle,
                          ),
                        ),
                      ),
                      Switch.adaptive(
                        value: _notificationEnabled,
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.buttonPrimary,
                        onChanged: (val) {
                          setState(() {
                            _notificationEnabled = val;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                ),
                const SizedBox(height: 12),

                // 2. Bahasa
                _buildSettingCard(
                  icon: Icons.language_rounded,
                  title: 'Bahasa',
                  subtitle: _selectedLanguage,
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final picked = await showDialog<String>(
                      context: context,
                      builder: (ctx) => SimpleDialog(
                        title: const Text('Pilih Bahasa Aplikasi'),
                        children: [
                          SimpleDialogOption(
                            onPressed: () => Navigator.pop(ctx, 'Indonesia'),
                            child: const Text('Indonesia (Default)'),
                          ),
                          SimpleDialogOption(
                            onPressed: () => Navigator.pop(ctx, 'English'),
                            child: const Text('English'),
                          ),
                        ],
                      ),
                    );
                    if (picked != null && mounted) {
                      setState(() => _selectedLanguage = picked);
                      messenger.showSnackBar(
                        SnackBar(content: Text('Bahasa diatur ke $picked')),
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),

                // 3. Keamanan
                _buildSettingCard(
                  icon: Icons.lock_rounded,
                  title: 'Keamanan & Reset Kata Sandi',
                  subtitle: 'Kirim tautan ubah kata sandi ke email akun Anda',
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final email =
                        ApiService.instance.currentUser?['email']?.toString() ??
                        '';
                    if (email.isEmpty) return;
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Keamanan Akun'),
                        content: Text(
                          'Kirim tautan reset kata sandi Firebase Auth ke $email?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Batal'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Kirim Email'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      try {
                        await FirebaseAuth.instance.sendPasswordResetEmail(
                          email: email,
                        );
                        if (mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Tautan reset kata sandi dikirim ke $email',
                              ),
                              backgroundColor: AppColors.statusGreen,
                            ),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Akun Google atau email belum terdaftar untuk reset sandi: $e',
                              ),
                            ),
                          );
                        }
                      }
                    }
                  },
                ),
                const SizedBox(height: 12),

                // 4. Tentang Aplikasi
                _buildSettingCard(
                  icon: Icons.info_rounded,
                  title: 'Tentang Aplikasi',
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Edunova Academy',
                      applicationVersion: '1.0.0',
                      applicationLegalese: '© 2026 Edunova Academy',
                    );
                  },
                ),
                const SizedBox(height: 12),

                // 5. URL Server API
                _buildSettingCard(
                  icon: Icons.dns_outlined,
                  title: 'URL Server API',
                  subtitle: ApiService.instance.baseUrl,
                  onTap: () async {
                    final ctrl = TextEditingController(
                      text: ApiService.instance.baseUrl.replaceAll('/api', ''),
                    );
                    await showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('URL Server Laravel'),
                        content: TextField(
                          controller: ctrl,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: 'https://domain-wasmer-anda.wasmer.app',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Batal'),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              await ApiService.instance.setBaseUrl(ctrl.text);
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (mounted) setState(() {});
                            },
                            child: const Text('Simpan'),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 36),

                // Logout Button: "Keluar"
                InkWell(
                  onTap: _showLogoutDialog,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.logoutBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Text(
                        'Keluar',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.statusRed,
                        ),
                      ),
                    ),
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

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.buttonPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onboardingTitle,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w400,
                        color: AppColors.onboardingSubtitle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
