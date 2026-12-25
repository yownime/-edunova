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
      _loadAbsensi();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal absen: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.onboardingTitle,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Absensi Kuliah',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadAbsensi,
                        child: ListView.separated(
                          padding: const EdgeInsets.all(24),
                          itemCount: _sessions.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final s = _sessions[index];
                            final mk =
                                s['mata_kuliah'] as Map<String, dynamic>?;
                            final statusSaya = s['status_saya']?.toString();
                            final isOpen = s['status_sesi'] == 'buka';

                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.cardBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mk?['nama_mata_kuliah']?.toString() ??
                                        'Mata Kuliah',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onboardingTitle,
                                    ),
                                  ),
                                  Text(
                                    '${s['judul_sesi']} • ${s['tanggal']}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: AppColors.onboardingSubtitle,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (statusSaya != null)
                                    Text(
                                      'Status Anda: ${statusSaya.toUpperCase()}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.statusGreen,
                                      ),
                                    )
                                  else if (isOpen)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: () => _submitHadir(
                                              s['id'] as int,
                                              'hadir',
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.buttonPrimary,
                                              foregroundColor: Colors.white,
                                            ),
                                            child: const Text('Hadir'),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        OutlinedButton(
                                          onPressed: () => _submitHadir(
                                            s['id'] as int,
                                            'izin',
                                          ),
                                          child: const Text('Izin'),
                                        ),
                                      ],
                                    )
                                  else
                                    const Text(
                                      'Sesi absensi ditutup',
                                      style: TextStyle(
                                        color: AppColors.statusRed,
                                        fontWeight: FontWeight.w600,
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
}
