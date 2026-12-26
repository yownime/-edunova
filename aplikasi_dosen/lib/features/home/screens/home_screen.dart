import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/screens/login_screen.dart';
import '../../materi/screens/detail_materi_dosen_screen.dart';
import '../../materi/screens/tambah_materi_screen.dart';
import '../../profile/screens/notifikasi_screen.dart';
import 'pengumuman_dosen_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  String? _errorMsg;
  Map<String, dynamic> _stats = {};
  List<dynamic> _materiTerbaru = [];
  List<dynamic> _pengumpulanTerbaru = [];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
    });
    try {
      final res = await ApiService.instance.get('/dashboard/dosen');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (!mounted) return;
      setState(() {
        _stats = Map<String, dynamic>.from(data['stats'] ?? {});
        _materiTerbaru = List<dynamic>.from(data['materi_terbaru'] ?? []);
        _pengumpulanTerbaru = List<dynamic>.from(
          data['pengumpulan_terbaru'] ?? [],
        );
      });
    } on ApiException catch (e) {
      if (e.statusCode == 401 && mounted) {
        await ApiService.instance.clearSession();
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
        return;
      }
      if (mounted) setState(() => _errorMsg = e.message);
    } catch (e) {
      if (mounted) {
        setState(() => _errorMsg = 'Tidak dapat terhubung ke server.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName =
        ApiService.instance.currentUser?['name']?.toString() ??
        'Dr. Andi Saputra';
    final unread = (_stats['unread_notifikasi'] ?? 0) as int;

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, $userName',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 21.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onboardingTitle,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Portal Dosen • MySQL & Firebase Aktif',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w400,
                          color: AppColors.onboardingSubtitle,
                        ),
                      ),
                    ],
                  ),
                ),
                Stack(
                  children: [
                    IconButton(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const NotifikasiScreen(),
                          ),
                        );
                        _loadDashboard();
                      },
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.buttonPrimary,
                        size: 28,
                      ),
                    ),
                    if (unread > 0)
                      Positioned(
                        right: 6,
                        top: 6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.statusRed,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$unread',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 22),

            if (_errorMsg != null) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDA4AF)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off_rounded, color: AppColors.statusRed, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMsg!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppColors.statusRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadDashboard,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            ],

            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              _buildStatsGrid(context),

            const SizedBox(height: 26),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Materi Terbaru',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onboardingTitle,
                  ),
                ),
                InkWell(
                  onTap: () async {
                    final added = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TambahMateriScreen(),
                      ),
                    );
                    if (added == true) _loadDashboard();
                  },
                  child: Text(
                    '+ Tambah',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.buttonPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_materiTerbaru.isEmpty)
              _buildEmptyCard('Belum ada materi. Tekan + Tambah untuk unggah.')
            else
              ..._materiTerbaru.map((m) {
                final mk = m['mata_kuliah'] as Map<String, dynamic>?;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailMateriDosenScreen(
                            title: m['judul']?.toString() ?? 'Materi',
                            subtitle:
                                '${mk?['nama_mata_kuliah'] ?? 'Mata Kuliah'} • Pertemuan ${m['pertemuan'] ?? 1}',
                            description:
                                m['deskripsi']?.toString() ??
                                'Materi perkuliahan.',
                            linkUrl:
                                (m['download_url'] ??
                                        m['file_path'] ??
                                        m['link_url'])
                                    ?.toString(),
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14.0),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.buttonPrimary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mk?['nama_mata_kuliah']?.toString() ??
                                      'Kuliah',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.0,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onboardingTitle,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  m['judul']?.toString() ?? '-',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.0,
                                    color: AppColors.onboardingSubtitle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Pengumpulan Terbaru',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onboardingTitle,
                  ),
                ),
                InkWell(
                  onTap: () => widget.onNavigateTab?.call(3),
                  child: Text(
                    'Beri Nilai →',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.buttonPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (_pengumpulanTerbaru.isEmpty)
              _buildEmptyCard('Belum ada tugas yang dikumpulkan mahasiswa.')
            else
              ..._pengumpulanTerbaru.map((p) {
                final mhs = p['mahasiswa'] as Map<String, dynamic>?;
                final tugas = p['tugas'] as Map<String, dynamic>?;
                final nilai = p['nilai'];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mhs?['name']?.toString() ?? 'Mahasiswa',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onboardingTitle,
                              ),
                            ),
                            Text(
                              tugas?['judul']?.toString() ?? '-',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.onboardingSubtitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: nilai != null
                              ? AppColors.statusGreen.withValues(alpha: 0.14)
                              : AppColors.buttonPrimary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          nilai != null ? 'Nilai $nilai' : 'Perlu Nilai',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: nilai != null
                                ? AppColors.statusGreen
                                : AppColors.buttonPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          color: AppColors.onboardingSubtitle,
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                value: '${_stats['kelas_saya'] ?? 0}',
                label: 'Kelas Saya',
                onTap: () => widget.onNavigateTab?.call(1),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildStatCard(
                value: '${_stats['total_mahasiswa'] ?? 0}',
                label: 'Mahasiswa',
                onTap: () => widget.onNavigateTab?.call(1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                value: '${_stats['tugas_aktif'] ?? 0}',
                label: 'Tugas Aktif',
                onTap: () => widget.onNavigateTab?.call(2),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildStatCard(
                value: '${_stats['pengumuman'] ?? 0}',
                label: 'Pengumuman',
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PengumumanDosenScreen(),
                    ),
                  );
                  _loadDashboard();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 82,
        decoration: BoxDecoration(
          color: AppColors.buttonPrimary,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.buttonPrimary.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22.0,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
