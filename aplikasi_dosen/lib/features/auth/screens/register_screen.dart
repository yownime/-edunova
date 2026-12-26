import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/services/google_auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../home/screens/main_navigation_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.plusJakartaSans()),
        backgroundColor: AppColors.onboardingTitle,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showErrorDialog({
    required String title,
    required String message,
  }) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.gpp_bad_rounded, color: AppColors.statusRed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onboardingTitle,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            color: AppColors.onboardingSubtitle,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonPrimary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Future<void> _onRegisterPressed() async {
    if (_isLoading) return;

    final nama = _namaController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (nama.isEmpty || email.isEmpty || password.isEmpty) {
      _showMessage('Lengkapi nama, email, dan password.');
      return;
    }

    if (password.length < 6) {
      _showMessage('Password minimal 6 karakter.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      await credential.user?.updateDisplayName(nama);

      final uid = credential.user!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'email': email,
        'nama': nama,
        'role': 'dosen',
        'authProvider': 'email',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await ApiService.instance.syncFirebaseUser(
        firebaseUid: uid,
        email: email,
        name: nama,
        role: 'dosen',
        authProvider: 'email',
        fcmToken: FcmService.instance.currentToken,
      );

      if (!mounted) return;
      _showMessage('Registrasi dosen berhasil & tersinkron ke MySQL.');
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'email-already-in-use' => 'Email ini sudah terdaftar.',
        'invalid-email' => 'Format email tidak valid.',
        'weak-password' => 'Password terlalu lemah (minimal 6 karakter).',
        _ => 'Gagal daftar Auth (${e.code}): ${e.message ?? ''}',
      };
      _showMessage(msg);
    } catch (e) {
      _showMessage('Gagal registrasi: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _onGoogleRegisterPressed() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final credential = await GoogleAuthService.instance.signInWithGoogle();
      final fbUser = credential.user!;

      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(fbUser.uid);
      final existing = await docRef.get();
      final existingRole = existing.data()?['role'] as String?;
      if (existingRole != null && existingRole != 'dosen') {
        await GoogleAuthService.instance.signOut();
        await _showErrorDialog(
          title: 'Akses Ditolak (Akun Mahasiswa)',
          message:
              'Akun Google ini terdaftar sebagai Mahasiswa. Silakan login melalui Aplikasi Edunova Mahasiswa.',
        );
        return;
      }

      if (!existing.exists) {
        await docRef.set({
          'email': fbUser.email ?? '',
          'nama': fbUser.displayName ?? 'Dosen Edunova',
          'role': 'dosen',
          'authProvider': 'google',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      await ApiService.instance.syncFirebaseUser(
        firebaseUid: fbUser.uid,
        email: fbUser.email ?? '',
        name: fbUser.displayName ?? 'Dosen Edunova',
        role: 'dosen',
        authProvider: 'google',
        fcmToken: FcmService.instance.currentToken,
        avatarUrl: fbUser.photoURL,
      );

      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    } on ApiException catch (e) {
      await GoogleAuthService.instance.signOut();
      await _showErrorDialog(
        title: e.statusCode == 403
            ? 'Akses Ditolak (Akun Mahasiswa)'
            : 'Daftar Gagal',
        message: e.message,
      );
    } catch (e) {
      await GoogleAuthService.instance.signOut();
      await _showErrorDialog(
        title: 'Daftar Google Gagal',
        message: '$e',
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.onboardingGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                const SizedBox(height: 28),
                Text(
                  'DAFTAR DOSEN',
                  style: GoogleFonts.cinzel(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: AppColors.buttonPrimary,
                  ),
                ),
                const SizedBox(height: 28),
                CustomTextField(
                  label: 'Nama Lengkap',
                  hint: 'Nama Lengkap & Gelar',
                  controller: _namaController,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Email',
                  hint: 'Email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Password',
                  hint: 'Minimal 6 karakter',
                  controller: _passwordController,
                  isPassword: true,
                  obscureText: _obscurePassword,
                  onToggleVisibility: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onRegisterPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Daftar dengan Email',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _onGoogleRegisterPressed,
                    icon: const Icon(
                      Icons.g_mobiledata_rounded,
                      size: 28,
                      color: Color(0xFFDB4437),
                    ),
                    label: Text(
                      'Daftar dengan Google',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(
                        color: AppColors.inputBorder,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  child: Text(
                    'Sudah punya akun? Masuk',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.linkBlue,
                    ),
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
