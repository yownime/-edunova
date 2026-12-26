import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/services/fcm_service.dart';
import '../../../core/services/google_auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../home/screens/main_navigation_screen.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
        backgroundColor: AppColors.onboardingTitle,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.statusRed.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.gpp_bad_rounded,
                color: AppColors.statusRed,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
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
            height: 1.45,
            color: AppColors.onboardingSubtitle,
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.buttonPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Mengerti',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan login. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah.';
      default:
        return e.message ?? 'Gagal login (${e.code}).';
    }
  }

  Future<void> _showServerConfigDialog() async {
    final controller = TextEditingController(
      text: ApiService.instance.baseUrl.replaceAll('/api', ''),
    );
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'URL Server Laravel',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emulator Android: http://10.0.2.2:8000\nWeb/Desktop: http://127.0.0.1:8000\nHP Fisik: http://IP-LAPTOP:8000',
              style: GoogleFonts.plusJakartaSans(fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'http://10.0.2.2:8000',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ApiService.instance.setBaseUrl(controller.text);
              if (ctx.mounted) Navigator.pop(ctx);
              _showMessage('Server URL: ${ApiService.instance.baseUrl}');
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _goToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, _, _) => const MainNavigationScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Future<void> _onLoginPressed() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Silakan masukkan Email dan Password');
      return;
    }

    setState(() => _isLoading = true);

    try {
      try {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(email: email, password: password);

        final fbUser = credential.user!;
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(fbUser.uid)
            .get();
        final fsRole = doc.data()?['role'] as String?;

        if (fsRole != null && fsRole != 'dosen') {
          await FirebaseAuth.instance.signOut();
          await _showErrorDialog(
            title: 'Akses Ditolak (Akun Mahasiswa)',
            message:
                'Akun ini khusus Mahasiswa. Silakan login melalui Aplikasi Edunova Mahasiswa.',
          );
          return;
        }

        await ApiService.instance.syncFirebaseUser(
          firebaseUid: fbUser.uid,
          email: fbUser.email ?? email,
          name:
              fbUser.displayName ??
              (doc.data()?['nama'] as String?) ??
              email.split('@').first,
          role: 'dosen',
          authProvider: 'email',
          fcmToken: FcmService.instance.currentToken,
          avatarUrl: fbUser.photoURL,
        );

        _goToHome();
        return;
      } on FirebaseAuthException catch (e) {
        if (e.code != 'user-not-found' && e.code != 'invalid-credential') {
          _showMessage(_mapAuthError(e));
          return;
        }
        // Fallback: login ke MySQL Laravel (untuk akun seeder/admin dashboard)
        final user = await ApiService.instance.loginBackend(
          email: email,
          password: password,
          fcmToken: FcmService.instance.currentToken,
        );
        if (user['role'] != 'dosen' && user['role'] != 'admin') {
          await ApiService.instance.clearSession();
          await _showErrorDialog(
            title: 'Akses Ditolak (Akun Mahasiswa)',
            message:
                'Akun ini khusus Mahasiswa. Silakan login melalui Aplikasi Edunova Mahasiswa.',
          );
          return;
        }
        _goToHome();
      }
    } on ApiException catch (e) {
      await GoogleAuthService.instance.signOut();
      await _showErrorDialog(
        title: e.statusCode == 403
            ? 'Akses Ditolak (Akun Mahasiswa)'
            : 'Login Gagal',
        message: e.message,
      );
    } catch (e) {
      _showMessage('Gagal terhubung ke server: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _onGoogleLoginPressed() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final credential = await GoogleAuthService.instance.signInWithGoogle();
      final fbUser = credential.user!;

      final userDocRef = FirebaseFirestore.instance
          .collection('users')
          .doc(fbUser.uid);
      final doc = await userDocRef.get();
      final existingRole = doc.data()?['role'] as String?;

      if (existingRole != null && existingRole != 'dosen') {
        await GoogleAuthService.instance.signOut();
        await _showErrorDialog(
          title: 'Akses Ditolak (Akun Mahasiswa)',
          message:
              'Akun Google ini terdaftar sebagai Mahasiswa. Silakan login melalui Aplikasi Edunova Mahasiswa.',
        );
        return;
      }

      if (!doc.exists) {
        await userDocRef.set({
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

      _goToHome();
    } on FirebaseAuthException catch (e) {
      _showMessage(_mapAuthError(e));
    } on ApiException catch (e) {
      await GoogleAuthService.instance.signOut();
      await _showErrorDialog(
        title: e.statusCode == 403
            ? 'Akses Ditolak (Akun Mahasiswa)'
            : 'Login Gagal',
        message: e.message,
      );
    } catch (e) {
      _showMessage('Google Sign-In gagal: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.onboardingGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        onPressed: _showServerConfigDialog,
                        tooltip: 'Atur URL Server Laravel',
                        icon: const Icon(
                          Icons.dns_outlined,
                          color: AppColors.buttonPrimary,
                        ),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: (size.width * 0.42).clamp(140.0, 190.0),
                            height: (size.width * 0.42).clamp(140.0, 190.0),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.school_rounded,
                                  size: 80,
                                  color: AppColors.buttonPrimary,
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'EDUNOVA ACADEMY',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cinzel(
                              fontSize: 18.0,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.8,
                              color: AppColors.buttonPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Portal Dosen',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onboardingSubtitle,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    CustomTextField(
                      label: 'Email',
                      hint: 'andi.saputra@edunova.ac.id',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 16),

                    CustomTextField(
                      label: 'Password',
                      hint: 'Password',
                      controller: _passwordController,
                      isPassword: true,
                      obscureText: _obscurePassword,
                      onToggleVisibility: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),

                    const SizedBox(height: 10),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ForgotPasswordScreen(),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Lupa Password?',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w500,
                            color: AppColors.linkBlue,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _onLoginPressed,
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
                                'Masuk',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15.0,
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
                        onPressed: _isLoading ? null : _onGoogleLoginPressed,
                        icon: const Icon(
                          Icons.g_mobiledata_rounded,
                          size: 28,
                          color: Color(0xFFDB4437),
                        ),
                        label: Text(
                          'Masuk dengan Google',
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

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.buttonPrimary,
                          elevation: 0,
                          side: const BorderSide(
                            color: AppColors.inputBorder,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Daftar Akun Email',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.buttonWhiteText,
                          ),
                        ),
                      ),
                    ),

                    const Spacer(),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
