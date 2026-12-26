import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/screens/pengumuman_dosen_screen.dart';
import '../../materi/screens/detail_materi_dosen_screen.dart';
import '../../materi/screens/tambah_materi_screen.dart';
import '../../tugas/screens/tambah_tugas_screen.dart';
import 'absensi_kelas_screen.dart';

class DetailKelasScreen extends StatefulWidget {
  final Map<String, dynamic> course;

  const DetailKelasScreen({super.key, required this.course});

  @override
  State<DetailKelasScreen> createState() => _DetailKelasScreenState();
}

class _DetailKelasScreenState extends State<DetailKelasScreen> {
  int _activeTab = 0; // 0 = Materi, 1 = Tugas, 2 = Pengumuman
  bool _loading = true;
  List<dynamic> _materis = [];
  List<dynamic> _tugas = [];
  List<dynamic> _pengumumans = [];

  int get _courseId => widget.course['id'] as int;
  String get _courseName =>
      widget.course['nama_mata_kuliah']?.toString() ?? 'Mata Kuliah';
  String get _courseCode =>
      widget.course['kode_mata_kuliah']?.toString() ?? '-';

  @override
  void initState() {
    super.initState();
    _loadClassDetails();
  }

  Future<void> _loadClassDetails() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.instance.get('/materi?mata_kuliah_id=$_courseId'),
        ApiService.instance.get('/tugas'),
        ApiService.instance.get('/pengumuman?mata_kuliah_id=$_courseId'),
      ]);

      final materis = List<dynamic>.from(results[0]['data'] ?? []);
      final allTugas = List<dynamic>.from(results[1]['data'] ?? []);
      final classTugas = allTugas
          .where((t) => t['mata_kuliah_id'] == _courseId)
          .toList();
      final pengumumans = List<dynamic>.from(results[2]['data'] ?? []);

      if (!mounted) return;
      setState(() {
        _materis = materis;
        _tugas = classTugas;
        _pengumumans = pengumumans;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openUrl(String? raw) async {
    final resolved = ApiService.instance.resolveAssetUrl(raw);
    final uri = resolved != null ? Uri.tryParse(resolved) : null;
    if (uri != null) {
      try {
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (ok) return;
      } catch (_) {}
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan tidak dapat dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hari = widget.course['hari']?.toString() ?? '-';
    final jam = widget.course['jam']?.toString() ?? '-';
    final ruangan = widget.course['ruangan']?.toString() ?? '-';
    final sks = widget.course['sks'] ?? 3;
    final semester = widget.course['semester'] ?? 5;
    final mhsCount = widget.course['mahasiswas_count'] ?? 0;
    final deskripsi = widget.course['deskripsi']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppColors.onboardingBgTop,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.onboardingGradient),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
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
                        'Detail Kelas',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _loadClassDetails,
                      tooltip: 'Muat Ulang',
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.buttonPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadClassDetails,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    children: [
                      // Hero Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF203A82), Color(0xFF3D6EF0)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF203A82).withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                _heroBadge(_courseCode),
                                _heroBadge('Semester $semester'),
                                _heroBadge('$sks SKS'),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _courseName,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  size: 15,
                                  color: Colors.white70,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '$hari, $jam • $ruangan',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (deskripsi.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                deskripsi,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.85),
                                  height: 1.4,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  _heroStat('$mhsCount', 'Mahasiswa'),
                                  _heroStat('${_materis.length}', 'Materi'),
                                  _heroStat('${_tugas.length}', 'Tugas'),
                                  _heroStat(
                                    '${_pengumumans.length}',
                                    'Pengumuman',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      Text(
                        'Aksi Cepat Kelas',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 2x2 Action Grid
                      Row(
                        children: [
                          Expanded(
                            child: _actionTile(
                              icon: Icons.how_to_reg_rounded,
                              title: 'Absensi',
                              subtitle: 'Kelola sesi hadir',
                              color: const Color(0xFF2563EB),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AbsensiKelasScreen(
                                      mataKuliahId: _courseId,
                                      className: _courseName,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _actionTile(
                              icon: Icons.campaign_rounded,
                              title: 'Pengumuman',
                              subtitle: 'Kirim info kelas',
                              color: const Color(0xFF0EA5E9),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PengumumanDosenScreen(
                                      initialMataKuliahId: _courseId,
                                      className: _courseName,
                                    ),
                                  ),
                                );
                                _loadClassDetails();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _actionTile(
                              icon: Icons.post_add_rounded,
                              title: 'Upload Materi',
                              subtitle: 'PDF / Modul baru',
                              color: const Color(0xFF059669),
                              onTap: () async {
                                final added = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TambahMateriScreen(
                                      initialCourseId: _courseId,
                                    ),
                                  ),
                                );
                                if (added == true) _loadClassDetails();
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _actionTile(
                              icon: Icons.assignment_add,
                              title: 'Buat Tugas',
                              subtitle: 'Deadline & lampiran',
                              color: const Color(0xFFD97706),
                              onTap: () async {
                                final added = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TambahTugasScreen(
                                      initialCourseId: _courseId,
                                    ),
                                  ),
                                );
                                if (added == true) _loadClassDetails();
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Segment Tabs
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            _segmentTab(0, 'Materi (${_materis.length})'),
                            _segmentTab(1, 'Tugas (${_tugas.length})'),
                            _segmentTab(2, 'Info (${_pengumumans.length})'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (_loading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else
                        _buildTabContent(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _heroStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onboardingTitle,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: AppColors.onboardingSubtitle,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segmentTab(int idx, String label) {
    final active = _activeTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.buttonPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.onboardingSubtitle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    if (_activeTab == 0) {
      if (_materis.isEmpty) {
        return _emptyState('Belum ada materi di kelas ini.');
      }
      return Column(
        children: _materis.map((m) {
          final link = (m['download_url'] ?? m['file_path'] ?? m['link_url'])
              ?.toString();
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailMateriDosenScreen(
                      title: m['judul']?.toString() ?? 'Materi',
                      subtitle:
                          '$_courseName • Pertemuan ${m['pertemuan'] ?? 1}',
                      description:
                          m['deskripsi']?.toString() ?? 'Materi perkuliahan.',
                      linkUrl: link,
                    ),
                  ),
                );
              },
              leading: CircleAvatar(
                backgroundColor: AppColors.buttonPrimary.withValues(alpha: 0.1),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.buttonPrimary,
                  size: 20,
                ),
              ),
              title: Text(
                m['judul']?.toString() ?? '-',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onboardingTitle,
                ),
              ),
              subtitle: Text(
                'Pertemuan ${m['pertemuan'] ?? 1}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppColors.onboardingSubtitle,
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          );
        }).toList(),
      );
    }

    if (_activeTab == 1) {
      if (_tugas.isEmpty) {
        return _emptyState('Belum ada tugas di kelas ini.');
      }
      return Column(
        children: _tugas.map((t) {
          final fileUrl = t['file_lampiran']?.toString();
          final count = t['pengumpulans_count'] ?? 0;
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t['judul']?.toString() ?? '-',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onboardingTitle,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Deadline: ${t['deadline'] ?? '-'} • $count dikumpulkan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.onboardingSubtitle,
                  ),
                ),
                if (ApiService.instance.resolveAssetUrl(fileUrl) != null) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _openUrl(fileUrl),
                    child: Text(
                      'Buka Lampiran Soal →',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.linkBlue,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      );
    }

    if (_pengumumans.isEmpty) {
      return _emptyState('Belum ada pengumuman di kelas ini.');
    }
    return Column(
      children: _pengumumans.map((p) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p['judul']?.toString() ?? '-',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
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
      }).toList(),
    );
  }

  Widget _emptyState(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          color: AppColors.onboardingSubtitle,
        ),
      ),
    );
  }
}
