import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import 'detail_kelas_screen.dart';

class ManajemenKelasScreen extends StatefulWidget {
  final bool showBackButton;

  const ManajemenKelasScreen({super.key, this.showBackButton = true});

  @override
  State<ManajemenKelasScreen> createState() => _ManajemenKelasScreenState();
}

class _ManajemenKelasScreenState extends State<ManajemenKelasScreen> {
  bool _loading = true;
  List<dynamic> _courses = [];

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.instance.get('/mata-kuliah');
      if (!mounted) return;
      setState(() => _courses = List<dynamic>.from(res['data'] ?? []));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat kelas: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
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
                    if (widget.showBackButton) ...[
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.onboardingTitle,
                          size: 24,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kelas yang Diampu',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 19.0,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onboardingTitle,
                            ),
                          ),
                          Text(
                            'Tap kartu kelas untuk absensi, materi, tugas & pengumuman',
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
              const SizedBox(height: 18),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadCourses,
                        child: _courses.isEmpty
                            ? ListView(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Container(
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      child: Text(
                                        'Belum ada kelas yang ditugaskan kepada akun Anda. Hubungi Admin Akademik untuk penugasan mata kuliah.',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          color: AppColors.onboardingSubtitle,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  0,
                                  24,
                                  24,
                                ),
                                itemCount: _courses.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, index) {
                                  final c = Map<String, dynamic>.from(
                                    _courses[index] as Map,
                                  );
                                  final name =
                                      c['nama_mata_kuliah']?.toString() ?? '-';
                                  final kode =
                                      c['kode_mata_kuliah']?.toString() ?? '-';
                                  final hari = c['hari']?.toString() ?? '-';
                                  final jam = c['jam']?.toString() ?? '-';
                                  final ruangan =
                                      c['ruangan']?.toString() ?? '-';
                                  final sks = c['sks'] ?? 3;
                                  final semester = c['semester'] ?? 5;
                                  final mhsCount = c['mahasiswas_count'] ?? 0;
                                  final materiCount = c['materis_count'] ?? 0;
                                  final tugasCount = c['tugas_count'] ?? 0;

                                  return InkWell(
                                    onTap: () async {
                                      await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              DetailKelasScreen(course: c),
                                        ),
                                      );
                                      _loadCourses();
                                    },
                                    borderRadius: BorderRadius.circular(18),
                                    child: Container(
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
                                            ).withValues(alpha: 0.06),
                                            blurRadius: 14,
                                            offset: const Offset(0, 5),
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
                                                      .withValues(alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  kode,
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 11.5,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: AppColors
                                                            .buttonPrimary,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFEEF2FF,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  'Semester $semester • $sks SKS',
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: const Color(
                                                          0xFF3730A3,
                                                        ),
                                                      ),
                                                ),
                                              ),
                                              const Spacer(),
                                              const Icon(
                                                Icons.arrow_forward_ios_rounded,
                                                size: 14,
                                                color: AppColors
                                                    .onboardingSubtitle,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            name,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.onboardingTitle,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.schedule_rounded,
                                                size: 14,
                                                color: AppColors
                                                    .onboardingSubtitle,
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  '$hari, $jam • $ruangan',
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12.5,
                                                        color: AppColors
                                                            .onboardingSubtitle,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 12,
                                            ),
                                            child: Divider(
                                              height: 1,
                                              color: Color(0xFFF1F5F9),
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              _metricPill(
                                                Icons.groups_rounded,
                                                '$mhsCount Mhs',
                                                const Color(0xFF059669),
                                              ),
                                              const SizedBox(width: 12),
                                              _metricPill(
                                                Icons.menu_book_rounded,
                                                '$materiCount Materi',
                                                AppColors.buttonPrimary,
                                              ),
                                              const SizedBox(width: 12),
                                              _metricPill(
                                                Icons.assignment_outlined,
                                                '$tugasCount Tugas',
                                                const Color(0xFFD97706),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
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

  Widget _metricPill(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: AppColors.onboardingTitle,
          ),
        ),
      ],
    );
  }
}
