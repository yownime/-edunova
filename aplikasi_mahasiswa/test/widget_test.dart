import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_mahasiswa/main.dart';
import 'package:aplikasi_mahasiswa/features/onboarding/screens/onboarding_screen.dart';
import 'package:aplikasi_mahasiswa/features/auth/screens/login_screen.dart';
import 'package:aplikasi_mahasiswa/features/auth/screens/forgot_password_screen.dart';
import 'package:aplikasi_mahasiswa/features/auth/screens/register_screen.dart';
import 'package:aplikasi_mahasiswa/features/home/screens/main_navigation_screen.dart';
import 'package:aplikasi_mahasiswa/features/jadwal/screens/jadwal_screen.dart';
import 'package:aplikasi_mahasiswa/features/kelas/screens/detail_kelas_mahasiswa_screen.dart';
import 'package:aplikasi_mahasiswa/features/kelas/screens/gabung_kelas_screen.dart';
import 'package:aplikasi_mahasiswa/features/materi/screens/materi_screen.dart';
import 'package:aplikasi_mahasiswa/features/materi/screens/detail_materi_screen.dart';
import 'package:aplikasi_mahasiswa/features/tugas/screens/tugas_screen.dart';
import 'package:aplikasi_mahasiswa/features/nilai/screens/nilai_screen.dart';
import 'package:aplikasi_mahasiswa/features/absensi/screens/absensi_mahasiswa_screen.dart';
import 'package:aplikasi_mahasiswa/features/pembayaran/screens/pembayaran_ukt_screen.dart';
import 'package:aplikasi_mahasiswa/features/notifikasi/screens/notifikasi_screen.dart';
import 'package:aplikasi_mahasiswa/features/profile/screens/profile_screen.dart';
import 'package:aplikasi_mahasiswa/features/profile/screens/edit_profile_screen.dart';
import 'package:aplikasi_mahasiswa/features/profile/screens/settings_screen.dart';
import 'package:aplikasi_mahasiswa/features/profile/screens/help_screen.dart';

void main() {
  testWidgets('Splash & onboarding smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EdunovaApp());
    expect(find.text('EDUNOVA ACADEMY'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    expect(find.text('Akses Materi Kuliah'), findsOneWidget);
  });

  testWidgets('Auth screens smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    expect(find.text('Portal Mahasiswa'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Masuk dengan Google'), findsOneWidget);
    expect(find.text('Lupa Password?'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordScreen()));
    expect(find.text('Lupa Password?'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    expect(find.text('DAFTAR MAHASISWA'), findsOneWidget);
    expect(find.text('Daftar dengan Email'), findsOneWidget);
    expect(find.text('Daftar dengan Google'), findsOneWidget);
  });

  testWidgets('Main navigation, midtrans, akademik & profile smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Tugas'), findsOneWidget);
    expect(find.text('Nilai'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: JadwalScreen()));
    expect(find.text('Jadwal Perkuliahan'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: GabungKelasScreen()));
    expect(find.text('Enroll Kelas (KRS)'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: DetailKelasMahasiswaScreen(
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

    await tester.pumpWidget(const MaterialApp(home: MateriScreen()));
    expect(find.text('Materi Perkuliahan'), findsOneWidget);

    const materi = MateriModel(
      title: 'Pertemuan 1 - Pengenalan SI',
      subtitle: 'Sistem Informasi',
      category: 'Sistem',
      icon: Icons.computer_rounded,
      description: 'Konsep dasar Sistem Informasi.',
      discussionPoints: ['Pengertian SI'],
    );
    await tester.pumpWidget(const MaterialApp(home: DetailMateriScreen(materi: materi)));
    expect(find.text('Detail Materi'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: TugasScreen()));
    expect(find.text('Daftar Tugas'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: NilaiScreen()));
    expect(find.text('Nilai & Transkrip'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: AbsensiMahasiswaScreen()));
    expect(find.text('Absensi Kuliah'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: PembayaranUktScreen()));
    expect(find.text('Pembayaran UKT & Tagihan'), findsOneWidget);
    expect(find.text('Midtrans Payment Gateway'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: NotifikasiMahasiswaScreen()));
    expect(find.text('Notifikasi'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    expect(find.text('Pembayaran UKT & Tagihan (Midtrans)'), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: EditProfileScreen()));
    expect(find.text('Edit Profil Mahasiswa'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: HelpScreen()));
    expect(find.text('Bantuan'), findsOneWidget);
  });
}
