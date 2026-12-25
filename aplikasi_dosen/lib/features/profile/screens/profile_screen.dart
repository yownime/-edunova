import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/services/google_auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/screens/login_screen.dart';
import '../../kelas/screens/manajemen_kelas_screen.dart';
import 'edit_profile_screen.dart';
import 'help_screen.dart';
import 'notifikasi_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _logout() async {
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
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ApiService.instance.currentUser ?? {};
    final name = user['name']?.toString() ?? 'Dr. Andi Saputra';
    final email = user['email']?.toString() ?? '-';
    final nidn = user['nim_nidn']?.toString() ?? '-';
    final prodi = user['prodi']?.toString() ?? 'Sistem Informasi';
    final provider = user['auth_provider']?.toString() ?? 'email';
    final hasFcm = FcmService.instance.currentToken != null;

    return Material(
      color: Colors.transparent,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Center(
              child: Container(
                width: 86,
                height: 86,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.ringMiddle,
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 52,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              name,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: AppColors.onboardingTitle,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'NIDN $nidn • $prodi',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: AppColors.onboardingSubtitle,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$email • Auth: ${provider.toUpperCase()} • FCM: ${hasFcm ? 'Aktif' : 'Web/Local'}',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                color: AppColors.buttonPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            _buildMenuCard(
              icon: Icons.edit_outlined,
              title: 'Edit Profil',
              onTap: () async {
                final updated = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
                if (updated == true && mounted) setState(() {});
              },
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              icon: Icons.notifications_outlined,
              title: 'Inbox Notifikasi & FCM',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotifikasiScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              icon: Icons.class_outlined,
              title: 'Manajemen Kelas',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManajemenKelasScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              icon: Icons.settings_outlined,
              title: 'Pengaturan',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              icon: Icons.help_outline_rounded,
              title: 'Bantuan',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HelpScreen()),
              ),
            ),
            const SizedBox(height: 12),
            _buildMenuCard(
              icon: Icons.logout_rounded,
              title: 'Keluar',
              isDestructive: true,
              onTap: () => _showLogoutDialog(context),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.statusRed : AppColors.onboardingTitle;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: color.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
