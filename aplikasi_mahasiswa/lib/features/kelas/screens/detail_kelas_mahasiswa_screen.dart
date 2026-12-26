import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../materi/screens/detail_materi_screen.dart';
import '../../materi/screens/materi_screen.dart';
import '../../tugas/screens/kumpulkan_tugas_screen.dart';
import '../../tugas/screens/tugas_screen.dart';

class DetailKelasMahasiswaScreen extends StatefulWidget {
  final Map<String, dynamic> course;

  const DetailKelasMahasiswaScreen({super.key, required this.course});

  @override
  State<DetailKelasMahasiswaScreen> createState() =>
      _DetailKelasMahasiswaScreenState();
}

class _DetailKelasMahasiswaScreenState
    extends State<DetailKelasMahasiswaScreen> {
  int _activeTab = 0; // 0 = Materi, 1 = Tugas, 2 = Absensi, 3 = Pengumuman
  bool _loading = true;
  bool _submitting = false;
  bool _dropped = false;

  List<dynamic> _materis = [];
  List<dynamic> _tugas = [];
  List<dynamic> _absensis = [];
  List<dynamic> _pengumumans = [];

  int get _courseId => widget.course['id'] as int;
  String get _courseName =>
      widget.course['nama_mata_kuliah']?.toString() ?? 'Mata Kuliah';
  String get _courseCode =>
      widget.course['kode_mata_kuliah']?.toString() ?? '-';

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.instance.get('/materi?mata_kuliah_id=$_courseId'),
        ApiService.instance.get('/tugas'),
        ApiService.instance.get('/absensi?mata_kuliah_id=$_courseId'),
        ApiService.instance.get('/pengumuman?mata_kuliah_id=$_courseId'),
      ]);

      final materis = List<dynamic>.from(results[0]['data'] ?? []);
      final allTugas = List<dynamic>.from(results[1]['data'] ?? []);
      final classTugas = allTugas
          .where((t) => t['mata_kuliah_id'] == _courseId)
          .toList();
      final absensis = List<dynamic>.from(results[2]['data'] ?? []);
      final pengumumans = List<dynamic>.from(results[3]['data'] ?? []);

      if (!mounted) return;
      setState(() {
        _materis = materis;
        _tugas = classTugas;
        _absensis = absensis;
        _pengumumans = pengumumans;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitAbsen(int absensiId, String status) async {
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
      await _loadAll();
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

  Future<void> _leaveClass() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Keluar dari Kelas?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Keluar dari "$_courseName"? Jadwal, materi, dan tugas kelas ini akan dihapus dari daftar kelas Anda.',
          style: GoogleFonts.plusJakartaSans(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ApiService.instance.delete('/mata-kuliah/$_courseId/leave');
      if (!mounted) return;
      _dropped = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Anda keluar dari kelas $_courseName')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal keluar kelas: $e')));
      }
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
    final dosen = widget.course['dosen'] as Map<String, dynamic>?;
    final dosenName = dosen?['name']?.toString() ?? '-';
    final hari = widget.course['hari']?.toString() ?? '-';
    final jam = widget.course['jam']?.toString() ?? '-';
    final ruangan = widget.course['ruangan']?.toString() ?? '-';
    final sks = widget.course['sks'] ?? 3;
    final semester = widget.course['semester'] ?? 5;
    final deskripsi = widget.course['deskripsi']?.toString() ?? '';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _dropped);
      },
      child: Scaffold(
        backgroundColor: AppColors.onboardingBgTop,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppColors.onboardingGradient,
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context, _dropped),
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
                            fontWeight: FontWeight.w800,
                            color: AppColors.onboardingTitle,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _loadAll,
                        tooltip: 'Muat Ulang',
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.buttonPrimary,
                        ),
                      ),
                      IconButton(
                        onPressed: _leaveClass,
                        tooltip: 'Keluar Kelas',
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.statusRed,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadAll,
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
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline_rounded,
                                    size: 15,
                                    color: Colors.white70,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Dosen: $dosenName',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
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
                                    size: 15,
                                    color: Colors.white70,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '$hari, $jam • $ruangan',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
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
                                  horizontal: 10,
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
                                    _heroStat('${_materis.length}', 'Materi'),
                                    _heroStat('${_tugas.length}', 'Tugas'),
                                    _heroStat('${_absensis.length}', 'Absensi'),
                                    _heroStat(
                                      '${_pengumumans.length}',
                                      'Info',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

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
                              _segmentTab(0, 'Materi'),
                              _segmentTab(1, 'Tugas'),
                              _segmentTab(2, 'Absensi'),
                              _segmentTab(3, 'Info'),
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
        return _emptyState('Belum ada materi yang diunggah untuk kelas ini.');
      }
      return Column(
        children: _materis.map((m) {
          final link = ApiService.instance.resolveAssetUrl(
            (m['download_url'] ?? m['file_path'] ?? m['link_url'])?.toString(),
          );
          final judul = m['judul']?.toString() ?? '-';
          final deskripsi =
              m['deskripsi']?.toString() ?? 'Materi perkuliahan.';
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailMateriScreen(
                      materi: MateriModel(
                        title: judul,
                        subtitle:
                            '$_courseName • Pertemuan ${m['pertemuan'] ?? 1}',
                        category: _courseName,
                        icon: Icons.menu_book_rounded,
                        description: deskripsi,
                        discussionPoints: [
                          if (link != null && link.isNotEmpty) 'Tautan: $link',
                          'Pertemuan ke-${m['pertemuan'] ?? 1}',
                        ],
                        linkUrl: link,
                      ),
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
                judul,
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
        return _emptyState('Belum ada tugas untuk kelas ini.');
      }
      return Column(
        children: _tugas.map((raw) {
          final t = Map<String, dynamic>.from(raw as Map);
          final sub = t['pengumpulan_saya'] as Map<String, dynamic>?;
          final lampiran = ApiService.instance.resolveAssetUrl(
            t['file_lampiran']?.toString(),
          );
          final statusText = sub == null
              ? 'Belum dikumpulkan'
              : (sub['nilai'] != null ? 'Nilai ${sub['nilai']}' : 'Diserahkan');
          final model = TugasModel(
            id: t['id'] as int,
            title: t['judul']?.toString() ?? '-',
            deadline: 'Batas: ${t['deadline'] ?? '-'}',
            status: statusText,
            course: _courseName,
            description: t['deskripsi']?.toString() ?? '',
            feedback: sub?['feedback']?.toString(),
            attachmentUrl: lampiran,
          );

          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        model.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: sub == null
                            ? const Color(0xFFFFF1F2)
                            : const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        statusText,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: sub == null
                              ? AppColors.statusRed
                              : const Color(0xFF15803D),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  model.deadline,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.onboardingSubtitle,
                  ),
                ),
                if (model.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    model.description,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: AppColors.onboardingSubtitle,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (lampiran != null && lampiran.isNotEmpty) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openUrl(lampiran),
                          icon: const Icon(Icons.attachment_rounded, size: 16),
                          label: const Text('Soal'),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    if (sub == null)
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final ok = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    KumpulkanTugasScreen(tugas: model),
                              ),
                            );
                            if (ok == true) _loadAll();
                          },
                          icon: const Icon(Icons.upload_file_rounded, size: 16),
                          label: const Text('Kumpulkan Tugas'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonPrimary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                if (model.feedback != null && model.feedback!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Feedback Dosen: ${model.feedback}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.buttonPrimary,
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      );
    }

    if (_activeTab == 2) {
      if (_absensis.isEmpty) {
        return _emptyState('Belum ada sesi absensi yang dibuka dosen.');
      }
      return Column(
        children: _absensis.map((s) {
          final statusSaya = s['status_saya']?.toString();
          final isOpen = s['status_sesi'] == 'buka';
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s['judul_sesi']?.toString() ?? 'Sesi Absensi',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isOpen
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isOpen ? 'DIBUKA' : 'DITUTUP',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isOpen
                              ? const Color(0xFF15803D)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Pertemuan ${s['pertemuan'] ?? 1} • ${s['tanggal'] ?? '-'}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: AppColors.onboardingSubtitle,
                  ),
                ),
                const SizedBox(height: 12),
                if (statusSaya != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(statusSaya).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Kehadiran Tercatat: ${statusSaya.toUpperCase()}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: _statusColor(statusSaya),
                      ),
                    ),
                  )
                else if (isOpen)
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _submitting
                              ? null
                              : () => _submitAbsen(s['id'] as int, 'hadir'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF059669),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Hadir'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _submitting
                              ? null
                              : () => _submitAbsen(s['id'] as int, 'izin'),
                          child: const Text('Izin'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _submitting
                              ? null
                              : () => _submitAbsen(s['id'] as int, 'sakit'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD97706),
                            side: const BorderSide(color: Color(0xFFD97706)),
                          ),
                          child: const Text('Sakit'),
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'Sesi absensi sudah ditutup oleh dosen.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.statusRed,
                    ),
                  ),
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
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p['judul']?.toString() ?? '-',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onboardingTitle,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                p['isi']?.toString() ?? '-',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: AppColors.onboardingSubtitle,
                  height: 1.45,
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
