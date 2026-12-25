import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _emailSent = false;
  String? _lastSentEmail;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {required Color color}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(color: Colors.white),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _onResetPressed() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showSnackBar(
        'Silakan masukkan email terdaftar Anda',
        color: AppColors.onboardingTitle,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      debugPrint('PASSWORD_RESET_REQUESTED: $email');

      if (mounted) {
        setState(() {
          _emailSent = true;
          _lastSentEmail = email;
        });
      }

      _showSnackBar(
        'Jika $email terdaftar, tautan reset telah dikirim. Cek Inbox/Spam.',
        color: AppColors.buttonPrimary,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('PASSWORD_RESET_ERROR: ${e.code} | ${e.message}');
      String message;
      switch (e.code) {
        case 'invalid-email':
          message = 'Format email tidak valid.';
          break;
        case 'user-not-found':
          message = 'Email belum terdaftar di sistem.';
          break;
        case 'too-many-requests':
          message = 'Terlalu banyak permintaan. Coba lagi nanti.';
          break;
        case 'network-request-failed':
          message = 'Koneksi internet bermasalah.';
          break;
        default:
          message = e.message ?? 'Gagal mengirim tautan reset (${e.code}).';
      }
      _showSnackBar(message, color: AppColors.onboardingTitle);
    } catch (e) {
      debugPrint('PASSWORD_RESET_UNKNOWN_ERROR: $e');
      _showSnackBar(
        'Terjadi kesalahan saat mengirim tautan reset.',
        color: AppColors.onboardingTitle,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.onboardingGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),

                // Back Arrow Button
                IconButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.onboardingTitle,
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),

                const SizedBox(height: 20),

                // Center Padlock Illustration (from Figma 05)
                Center(child: _buildLockIllustration()),

                const SizedBox(height: 28),

                // Title: Lupa Password?
                Center(
                  child: Text(
                    'Lupa Password?',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onboardingTitle,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Subtitle
                Center(
                  child: Text(
                    'Masukkan email yang terdaftar.\nKami akan mengirim tautan untuk mengatur\nulang password kamu.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                      color: AppColors.onboardingSubtitle,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Email Input Field
                CustomTextField(
                  label: 'Email',
                  hint: 'Email',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),

                if (_emailSent && _lastSentEmail != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.buttonPrimary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      'Permintaan reset untuk $_lastSentEmail sudah diproses. Periksa Inbox, Spam, atau All Mail.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: AppColors.onboardingTitle,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Solid Blue Button: Kirim Tautan Reset / Kirim Ulang
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _onResetPressed,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonPrimary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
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
                            _emailSent
                                ? 'Kirim Ulang Tautan'
                                : 'Kirim Tautan Reset',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 18),

                // "Kembali ke Login" Link
                Center(
                  child: TextButton(
                    onPressed: _isLoading ? null : () => Navigator.pop(context),
                    child: Text(
                      'Kembali ke Login',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.linkBlue,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLockIllustration() {
    return SizedBox(
      width: 220,
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Soft ground shadow ellipse
          Positioned(
            bottom: 4,
            child: Container(
              width: 130,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.dotInactive.withValues(alpha: 0.5),
                borderRadius: const BorderRadius.all(
                  Radius.elliptical(130, 16),
                ),
              ),
            ),
          ),

          // Outer Soft Glow Circle
          Container(
            width: 195,
            height: 195,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.ringOuter.withValues(alpha: 0.8),
            ),
          ),

          // White Sparkle Dot at top-left
          Positioned(
            top: 50,
            left: 28,
            child: Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
            ),
          ),

          // Yellow/Amber Accent Dot at top-right
          Positioned(
            top: 42,
            right: 28,
            child: Container(
              width: 15,
              height: 15,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lockAmber,
              ),
            ),
          ),

          // Inner Light Blue Circle
          Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.ringMiddle,
            ),
            child: Center(
              // Padlock Graphic
              child: SizedBox(
                width: 68,
                height: 80,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    // Padlock Shackle
                    Positioned(
                      top: 0,
                      child: Container(
                        width: 44,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(22),
                          ),
                          border: Border.all(
                            color: AppColors.onboardingTitle,
                            width: 7.0,
                          ),
                        ),
                      ),
                    ),

                    // Padlock White Body
                    Positioned(
                      bottom: 0,
                      child: Container(
                        width: 66,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          // Keyhole
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.buttonPrimary,
                                ),
                              ),
                              Container(
                                width: 5,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: AppColors.buttonPrimary,
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
