import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';

class AbsensiMahasiswaScreen extends StatefulWidget {
  const AbsensiMahasiswaScreen({super.key});

  @override
  State<AbsensiMahasiswaScreen> createState() => _AbsensiMahasiswaScreenState();
}

class _AbsensiMahasiswaScreenState extends State<AbsensiMahasiswaScreen> {
  bool _loading = true;
  bool _submitting = false;
  List<dynamic> _sessions = [];

  @override
  void initState() {
    super.initState();
    _loadAbsensi();
  }

  Future<void> _loadAbsensi() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.instance.get('/absensi');
      if (!mounted) return;
      setState(() => _sessions = List<dynamic>.from(res['data'] ?? []));
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitHadir(int absensiId, String status) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await ApiService.instance.post('/absensi/$absensiId/hadir', {
        'status': status,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kehadiran tercatat: ${status.toUpperCase()}'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      await _loadAbsensi();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal absen: $e')));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'hadir':
        return const Color(0xFF059669);
      case 'izin':
        return const Color(0xFF2563EB);
      case 'sakit':
        return const Color(0xFFD97706);
      case 'alpha':
        return const Color(0xFFDC2626);
      default:
        return AppColors.buttonPrimary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final openSessions = _sessions
        .where((s) => s['status_sesi'] == 'buka' && s['status_saya'] == null)
        .length;
    final hadirCount = _sessions
        .where((s) => s['status_saya']?.toString().toLowerCase() == 'hadir')
        .length;
    final izinSakitCount = _sessions.where((s) {
      final st = s['status_saya']?.toString().toLowerCase();
      return st == 'izin' || st == 'sakit';
    }).length;

    return Scaffold(
      backgroundColor: AppColors.onboardingBgTop,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.onboardingGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Absensi Kuliah',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _loadAbsensi,
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.buttonPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Summary Hero Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF203A82), Color(0xFF3D6EF0)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _bannerStat('$openSessions', 'Perlu Absen'),
                      _divider(),
                      _bannerStat('$hadirCount', 'Hadir'),
                      _divider(),
                      _bannerStat('$izinSakitCount', 'Izin / Sakit'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadAbsensi,
                        child: _sessions.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.event_available_rounded,
                                          size: 46,
                                          color: AppColors.buttonPrimary
                                              .withValues(alpha: 0.5),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'Belum ada sesi absensi',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                            color: AppColors.onboardingTitle,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Sesi absensi akan tampil otomatis saat dosen membuka presensi di kelas yang Anda ikuti.',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12.5,
                                            color: AppColors.onboardingSubtitle,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  4,
                                  20,
                                  24,
                                ),
                                itemCount: _sessions.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, index) {
                                  final s = _sessions[index];
                                  final mk =
                                      s['mata_kuliah'] as Map<String, dynamic>?;
                                  final statusSaya =
                                      s['status_saya']?.toString();
                                  final isOpen = s['status_sesi'] == 'buka';

                                  return Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF203A82,
                                          ).withValues(alpha: 0.05),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.buttonPrimary
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                mk?['kode_mata_kuliah']
                                                        ?.toString() ??
                                                    'KELAS',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: AppColors
                                                          .buttonPrimary,
                                                    ),
                                              ),
                                            ),
                                            const Spacer(),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: isOpen
                                                    ? const Color(0xFFDCFCE7)
                                                    : const Color(0xFFF1F5F9),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                isOpen
                                                    ? 'DIBUKA'
                                                    : 'DITUTUP',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: isOpen
                                                          ? const Color(
                                                              0xFF15803D,
                                                            )
                                                          : const Color(
                                                              0xFF64748B,
                                                            ),
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          mk?['nama_mata_kuliah']?.toString() ??
                                              'Mata Kuliah',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.onboardingTitle,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${s['judul_sesi']} • ${s['tanggal']}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: AppColors.onboardingSubtitle,
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        if (statusSaya != null)
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _statusColor(statusSaya)
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.check_circle_rounded,
                                                  size: 18,
                                                  color: _statusColor(
                                                    statusSaya,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'Kehadiran Tercatat: ${statusSaya.toUpperCase()}',
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: _statusColor(
                                                          statusSaya,
                                                        ),
                                                      ),
                                                ),
                                              ],
                                            ),
                                          )
                                        else if (isOpen)
                                          Row(
                                            children: [
                                              Expanded(
                                                flex: 2,
                                                child: ElevatedButton.icon(
                                                  onPressed: _submitting
                                                      ? null
                                                      : () => _submitHadir(
                                                          s['id'] as int,
                                                          'hadir',
                                                        ),
                                                  icon: const Icon(
                                                    Icons.check_rounded,
                                                    size: 16,
                                                  ),
                                                  label: const Text('Hadir'),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(0xFF059669),
                                                    foregroundColor:
                                                        Colors.white,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: OutlinedButton(
                                                  onPressed: _submitting
                                                      ? null
                                                      : () => _submitHadir(
                                                          s['id'] as int,
                                                          'izin',
                                                        ),
                                                  style: OutlinedButton.styleFrom(
                                                    foregroundColor:
                                                        AppColors.buttonPrimary,
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 4,
                                                        ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                    ),
                                                  ),
                                                  child: const Text('Izin'),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: OutlinedButton(
                                                  onPressed: _submitting
                                                      ? null
                                                      : () => _submitHadir(
                                                          s['id'] as int,
                                                          'sakit',
                                                        ),
                                                  style: OutlinedButton.styleFrom(
                                                    foregroundColor:
                                                        const Color(0xFFD97706),
                                                    side: const BorderSide(
                                                      color: Color(0xFFD97706),
                                                    ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 4,
                                                        ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                    ),
                                                  ),
                                                  child: const Text('Sakit'),
                                                ),
                                              ),
                                            ],
                                          )
                                        else
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFF1F2),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              'Sesi absensi sudah ditutup oleh dosen',
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors.statusRed,
                                                  ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bannerStat(String val, String label) {
    return Column(
      children: [
        Text(
          val,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white.withValues(alpha: 0.25),
    );
  }
}
