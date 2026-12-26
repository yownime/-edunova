import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../absensi/screens/absensi_mahasiswa_screen.dart';
import '../../auth/screens/login_screen.dart';
import '../../kelas/screens/detail_kelas_mahasiswa_screen.dart';
import '../../kelas/screens/gabung_kelas_screen.dart';
import '../../materi/screens/materi_screen.dart';
import '../../notifikasi/screens/notifikasi_screen.dart';
import '../../pembayaran/screens/pembayaran_ukt_screen.dart';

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
  List<dynamic> _jadwal = [];
  List<dynamic> _pengumuman = [];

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
      final res = await ApiService.instance.get('/dashboard/mahasiswa');
      final data = res['data'] as Map<String, dynamic>? ?? {};
      if (!mounted) return;
      setState(() {
        _stats = Map<String, dynamic>.from(data['stats'] ?? {});
        _jadwal = List<dynamic>.from(data['jadwal'] ?? []);
        _pengumuman = List<dynamic>.from(data['pengumuman'] ?? []);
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
    } catch (_) {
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
        ApiService.instance.currentUser?['name']?.toString() ?? 'Siti Amelia';
    final unread = (_stats['unread_notifikasi'] ?? 0) as int;
    final tagihanAktif = (_stats['tagihan_aktif'] ?? 0) as int;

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
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onboardingTitle,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Portal Kuliah • MySQL, Firebase & Midtrans',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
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
                            builder: (_) => const NotifikasiMahasiswaScreen(),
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

            const SizedBox(height: 20),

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

            // Quick Actions Grid (Materi, Tugas, Absensi, Bayar UKT Midtrans)
            Row(
              children: [
                Expanded(
                  child: _quickAction(
                    icon: Icons.menu_book_rounded,
                    label: 'Materi',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MateriScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickAction(
                    icon: Icons.assignment_outlined,
                    label: 'Tugas (${_stats['tugas_belum_kumpul'] ?? 0})',
                    onTap: () => widget.onNavigateTab?.call(2),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickAction(
                    icon: Icons.how_to_reg_rounded,
                    label: 'Absensi',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AbsensiMahasiswaScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _quickAction(
                    icon: Icons.payments_outlined,
                    label: tagihanAktif > 0
                        ? 'UKT ($tagihanAktif)'
                        : 'Bayar UKT',
                    highlight: tagihanAktif > 0,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PembayaranUktScreen(),
                        ),
                      );
                      _loadDashboard();
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Banner Pembayaran UKT Midtrans
            InkWell(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PembayaranUktScreen(),
                  ),
                );
                _loadDashboard();
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.buttonPrimary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.credit_card_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pembayaran UKT & Tagihan (Midtrans)',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tagihanAktif > 0
                                ? '$tagihanAktif tagihan aktif menunggu pembayaran'
                                : 'Semua tagihan kuliah Anda sudah lunas',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Pengumuman Kelas',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: AppColors.onboardingTitle,
              ),
            ),
            const SizedBox(height: 10),

            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_pengumuman.isEmpty)
              _emptyCard('Belum ada pengumuman dari kelas yang Anda ikuti.')
            else
              ..._pengumuman.map((p) {
                final mk = p['mata_kuliah'] as Map<String, dynamic>?;
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF203A82).withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (mk != null) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.buttonPrimary.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${mk['kode_mata_kuliah']} • ${mk['nama_mata_kuliah']}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.buttonPrimary,
                            ),
                          ),
                        ),
                      ],
                      Text(
                        p['judul']?.toString() ?? '-',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        p['isi']?.toString() ?? '-',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: AppColors.onboardingSubtitle,
                        ),
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Kelas Saya',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onboardingTitle,
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final changed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GabungKelasScreen(),
                      ),
                    );
                    if (changed == true) _loadDashboard();
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                  label: const Text('Gabung Kelas'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (!_loading && _jadwal.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Anda belum bergabung ke kelas mana pun.',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pilih semester dan enroll kelas di katalog untuk melihat jadwal, materi, dan tugas.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.onboardingSubtitle,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final changed = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const GabungKelasScreen(),
                          ),
                        );
                        if (changed == true) _loadDashboard();
                      },
                      icon: const Icon(Icons.login_rounded, size: 18),
                      label: const Text('Enroll Kelas Sekarang'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPrimary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._jadwal.map((rawMk) {
                final mk = Map<String, dynamic>.from(rawMk as Map);
                final dosen = mk['dosen'] as Map<String, dynamic>?;
                final kode = mk['kode_mata_kuliah']?.toString() ?? '-';
                final nama = mk['nama_mata_kuliah']?.toString() ?? '-';
                final semester = mk['semester'] ?? '-';
                final sks = mk['sks'] ?? 3;
                final hari = mk['hari']?.toString() ?? '-';
                final jam = mk['jam']?.toString() ?? '-';
                final ruangan = mk['ruangan']?.toString() ?? '-';

                return InkWell(
                  onTap: () async {
                    final changed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailKelasMahasiswaScreen(course: mk),
                      ),
                    );
                    if (changed == true) _loadDashboard();
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF203A82).withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.buttonPrimary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                kode,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.buttonPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF2FF),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Semester $semester • $sks SKS',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF3730A3),
                                ),
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14,
                              color: AppColors.onboardingSubtitle,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          nama,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.onboardingTitle,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              size: 14,
                              color: AppColors.buttonPrimary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                dosen?['name']?.toString() ?? '-',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.onboardingTitle,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: AppColors.onboardingSubtitle,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '$hari, $jam • $ruangan',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.onboardingSubtitle,
                                ),
                              ),
                            ),
                            Text(
                              'Masuk Kelas →',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.buttonPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),

            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _emptyCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          color: AppColors.onboardingSubtitle,
        ),
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool highlight = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: highlight ? const Color(0xFFFFF4E5) : AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: highlight
              ? Border.all(color: Colors.orange.shade300)
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: highlight ? Colors.orange.shade800 : AppColors.buttonPrimary,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.onboardingTitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
