import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/screens/main_navigation_screen.dart';
import '../../onboarding/screens/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  late final AnimationController _loadingController;
  late final Animation<double> _loadingAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Entrance animation for logo and texts
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    ));

    // 2. Loading line animation (progresses from 0% to 100%)
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _loadingAnimation = CurvedAnimation(
      parent: _loadingController,
      curve: Curves.easeInOutCubic,
    );

    // Navigate to next screen when loading finishes
    _loadingController.addStatusListener((status) async {
      if (status == AnimationStatus.completed && mounted) {
        final valid = await ApiService.instance.validateSession();
        if (!mounted) return;
        final nextPage = valid
            ? const MainNavigationScreen()
            : const OnboardingScreen();
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 600),
            pageBuilder: (context, animation, secondaryAnimation) => nextPage,
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });

    // Start sequence
    _entranceController.forward().then((_) {
      if (mounted) {
        _loadingController.forward();
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Set status bar to transparent with light icons
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  const Spacer(flex: 3),

                  // Center Logo & Title Block
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Logo: Open Book + Mortarboard
                        SizedBox(
                          width: (size.width * 0.70).clamp(240.0, 330.0),
                          child: AspectRatio(
                            aspectRatio: 804 / 740,
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 38),

                        // Title: EDUNOVA ACADEMY (Serif Roman Caps)
                        Text(
                          'EDUNOVA ACADEMY',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cinzel(
                            fontSize: 25.0,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2.0,
                            color: AppColors.textWhite,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Bottom Tagline & Animated Loading Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tagline from Figma
                        Text(
                          'Belajar lebih mudah, terhubung lebih dekat',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textWhite.withValues(alpha: 0.95),
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Animated Progress Bar (Garis Loading)
                        _buildAnimatedLoadingBar(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 44),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLoadingBar() {
    const double totalWidth = 142.0;
    const double barHeight = 6.0;

    return Container(
      width: totalWidth,
      height: barHeight,
      decoration: BoxDecoration(
        color: AppColors.indicatorTrack,
        borderRadius: BorderRadius.circular(barHeight / 2),
      ),
      alignment: Alignment.centerLeft,
      child: AnimatedBuilder(
        animation: _loadingAnimation,
        builder: (context, child) {
          final progressWidth = totalWidth * _loadingAnimation.value;

          return Container(
            width: progressWidth,
            height: barHeight,
            decoration: BoxDecoration(
              color: AppColors.indicatorActive,
              borderRadius: BorderRadius.circular(barHeight / 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.4),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
