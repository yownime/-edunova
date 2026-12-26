import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_dosen/main.dart';
import 'package:aplikasi_dosen/features/onboarding/screens/onboarding_screen.dart';
import 'package:aplikasi_dosen/features/auth/screens/login_screen.dart';
import 'package:aplikasi_dosen/features/auth/screens/forgot_password_screen.dart';
import 'package:aplikasi_dosen/features/auth/screens/register_screen.dart';
import 'package:aplikasi_dosen/features/home/screens/main_navigation_screen.dart';
import 'package:aplikasi_dosen/features/home/screens/pengumuman_dosen_screen.dart';
import 'package:aplikasi_dosen/features/kelas/screens/manajemen_kelas_screen.dart';
import 'package:aplikasi_dosen/features/kelas/screens/tambah_kelas_screen.dart';
import 'package:aplikasi_dosen/features/kelas/screens/absensi_kelas_screen.dart';
import 'package:aplikasi_dosen/features/kelas/screens/detail_kelas_screen.dart';
import 'package:aplikasi_dosen/features/materi/screens/detail_materi_dosen_screen.dart';
import 'package:aplikasi_dosen/features/materi/screens/tambah_materi_screen.dart';
import 'package:aplikasi_dosen/features/tugas/screens/tugas_screen.dart';
import 'package:aplikasi_dosen/features/tugas/screens/tambah_tugas_screen.dart';
import 'package:aplikasi_dosen/features/nilai/screens/nilai_screen.dart';
import 'package:aplikasi_dosen/features/profile/screens/profile_screen.dart';
import 'package:aplikasi_dosen/features/profile/screens/edit_profile_screen.dart';
import 'package:aplikasi_dosen/features/profile/screens/settings_screen.dart';
import 'package:aplikasi_dosen/features/profile/screens/notifikasi_screen.dart';
import 'package:aplikasi_dosen/features/profile/screens/bahasa_screen.dart';
import 'package:aplikasi_dosen/features/profile/screens/help_screen.dart';

void main() {
  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EdunovaApp());
    expect(find.text('EDUNOVA ACADEMY'), findsOneWidget);
    expect(find.text('Belajar lebih mudah, terhubung lebih dekat'), findsOneWidget);
  });

  testWidgets('Onboarding screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    expect(find.text('Akses Materi Kuliah'), findsOneWidget);
    expect(find.text('Lanjut'), findsOneWidget);
  });

  testWidgets('Login screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    expect(find.text('EDUNOVA ACADEMY'), findsOneWidget);
    expect(find.text('Portal Dosen'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(find.text('Lupa Password?'), findsOneWidget);
  });

  testWidgets('Forgot password & register smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordScreen()));
    expect(find.text('Lupa Password?'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    expect(find.text('DAFTAR DOSEN'), findsOneWidget);
    expect(find.text('Daftar dengan Email'), findsOneWidget);
    expect(find.text('Daftar dengan Google'), findsOneWidget);
  });

  testWidgets('Main navigation, akademik, nilai & profile smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Kelas'), findsOneWidget);
    expect(find.text('Tugas'), findsOneWidget);
    expect(find.text('Nilai'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ManajemenKelasScreen()));
    expect(find.text('Kelas yang Diampu'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: DetailKelasScreen(
          course: {
            'id': 1,
            'kode_mata_kuliah': 'SI501',
            'nama_mata_kuliah': 'Sistem Informasi',
            'semester': 5,
            'sks': 3,
          },
        ),
      ),
    );
    expect(find.text('Detail Kelas'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: TambahKelasScreen()));
    expect(find.text('Tambah Kelas Baru'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: AbsensiKelasScreen()));
    expect(find.textContaining('Absensi'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: DetailMateriDosenScreen()));
    expect(find.text('Detail Materi'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: TambahMateriScreen()));
    expect(find.text('Tambah Materi'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: TugasScreen()));
    expect(find.text('Manajemen Tugas'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: TambahTugasScreen()));
    expect(find.text('Tambah Tugas'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: NilaiScreen()));
    expect(find.text('Penilaian Tugas Mahasiswa'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: PengumumanDosenScreen()));
    expect(find.text('Pengumuman Kelas'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Inbox Notifikasi & FCM'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: EditProfileScreen()));
    expect(find.text('Edit Profil Dosen'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: NotifikasiScreen()));
    expect(find.text('Notifikasi & FCM'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: BahasaScreen()));
    expect(find.text('Bahasa'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: HelpScreen()));
    expect(find.text('Bantuan'), findsOneWidget);
  });
}
