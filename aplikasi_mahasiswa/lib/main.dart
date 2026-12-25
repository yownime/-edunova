import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/services/api_service.dart';
import 'core/services/fcm_service.dart';
import 'core/theme/app_colors.dart';
import 'features/splash/screens/splash_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await ApiService.instance.init();
  await FcmService.instance.init();
  runApp(const EdunovaApp());
}

class EdunovaApp extends StatelessWidget {
  const EdunovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Edunova Academy - Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.gradientBottom,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.brandDarkBlue,
          primary: AppColors.brandDarkBlue,
          secondary: AppColors.brandTeal,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      home: const SplashScreen(),
    );
  }
}
