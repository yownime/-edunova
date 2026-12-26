import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';

class AbsensiKelasScreen extends StatefulWidget {
  final int? mataKuliahId;
  final String className;

  const AbsensiKelasScreen({
    super.key,
    this.mataKuliahId,
    this.className = 'Sistem Informasi',
  });

  @override
  State<AbsensiKelasScreen> createState() => _AbsensiKelasScreenState();
}

class _AbsensiKelasScreenState extends State<AbsensiKelasScreen> {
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
      final path = widget.mataKuliahId != null
          ? '/absensi?mata_kuliah_id=${widget.mataKuliahId}'
          : '/absensi';
      final res = await ApiService.instance.get(path);
      if (!mounted) return;
      setState(() => _sessions = List<dynamic>.from(res['data'] ?? []));
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _bukaSesiBaru() async {
    if (widget.mataKuliahId == null) return;
    final nextMeet = _sessions.length + 1;
    final ctrl = TextEditingController(
      text: 'Pertemuan $nextMeet - ${widget.className}',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Buka Sesi Absensi Baru',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mahasiswa di kelas ini akan langsung menerima notifikasi untuk konfirmasi kehadiran.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: AppColors.onboardingSubtitle,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                labelText: 'Judul Sesi Pertemuan',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.buttonPrimary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Buka Sesi'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ApiService.instance.post('/absensi', {
        'mata_kuliah_id': widget.mataKuliahId,
        'judul_sesi': ctrl.text.trim().isEmpty
            ? 'Pertemuan $nextMeet'
            : ctrl.text.trim(),
        'pertemuan': nextMeet,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi absensi dibuka & notifikasi dikirim!'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      _loadAbsensi();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal membuka sesi: $e')));
      }
    }
  }

  Future<void> _toggleStatusSesi(int id) async {
    try {
      await ApiService.instance.put('/absensi/$id/tutup', {});
      _loadAbsensi();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal ubah status sesi: $e')));
      }
    }
  }

  Future<void> _setStudentStatus(
    int absensiId,
    int mahasiswaId,
    String namaMhs,
    String currentStatus,
  ) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ubah Status Kehadiran',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.onboardingTitle,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              namaMhs,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.onboardingSubtitle,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _statusChoice(ctx, 'hadir', 'Hadir', const Color(0xFF059669), currentStatus),
                _statusChoice(ctx, 'izin', 'Izin', const Color(0xFF2563EB), currentStatus),
                _statusChoice(ctx, 'sakit', 'Sakit', const Color(0xFFD97706), currentStatus),
                _statusChoice(ctx, 'alpha', 'Alpha', const Color(0xFFDC2626), currentStatus),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
    if (chosen == null) return;

    try {
      await ApiService.instance.post('/absensi/$absensiId/hadir', {
        'mahasiswa_id': mahasiswaId,
        'status': chosen,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status $namaMhs diperbarui: ${chosen.toUpperCase()}'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      _loadAbsensi();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal update absensi: $e')));
      }
    }
  }

  Widget _statusChoice(
    BuildContext ctx,
    String value,
    String label,
    Color color,
    String current,
  ) {
    final active = current == value;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: color,
      labelStyle: GoogleFonts.plusJakartaSans(
        fontWeight: FontWeight.w700,
        color: active ? Colors.white : color,
      ),
      side: BorderSide(color: color.withValues(alpha: 0.45)),
      onSelected: (_) => Navigator.pop(ctx, value),
    );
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
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final openCount = _sessions.where((s) => s['status_sesi'] == 'buka').length;
    final totalHadir = _sessions.fold<int>(
      0,
      (sum, s) => sum + ((s['jumlah_hadir'] as num?)?.toInt() ?? 0),
    );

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Absensi Kelas',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onboardingTitle,
                            ),
                          ),
                          Text(
                            widget.className,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.onboardingSubtitle,
                            ),
                          ),
                        ],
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

              // Summary Banner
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
                      _bannerStat('${_sessions.length}', 'Total Sesi'),
                      _divider(),
                      _bannerStat('$openCount', 'Sedang Dibuka'),
                      _divider(),
                      _bannerStat('$totalHadir', 'Total Hadir'),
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
                                          Icons.how_to_reg_rounded,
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
                                          'Tekan tombol Buka Sesi Absensi Baru di bawah agar mahasiswa dapat melakukan presensi.',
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
                                  final s = Map<String, dynamic>.from(
                                    _sessions[index] as Map,
                                  );
                                  final isOpen = s['status_sesi'] == 'buka';
                                  final details = List<dynamic>.from(
                                    s['details'] ?? [],
                                  );
                                  final mk =
                                      s['mata_kuliah'] as Map<String, dynamic>?;
                                  final roster = List<dynamic>.from(
                                    mk?['mahasiswas'] ?? [],
                                  );

                                  final detailByStudent =
                                      <int, Map<String, dynamic>>{};
                                  for (final d in details) {
                                    final map = Map<String, dynamic>.from(
                                      d as Map,
                                    );
                                    final mId = map['mahasiswa_id'];
                                    if (mId is int) detailByStudent[mId] = map;
                                  }

                                  final combinedRoster = <Map<String, dynamic>>[];
                                  for (final m in roster) {
                                    final mMap = Map<String, dynamic>.from(
                                      m as Map,
                                    );
                                    final mId = mMap['id'] as int;
                                    final det = detailByStudent[mId];
                                    combinedRoster.add({
                                      'id': mId,
                                      'name': mMap['name']?.toString() ?? '-',
                                      'nim':
                                          mMap['nim_nidn']?.toString() ?? '-',
                                      'status':
                                          det?['status']?.toString() ??
                                          'belum',
                                    });
                                  }
                                  for (final d in details) {
                                    final dMap = Map<String, dynamic>.from(
                                      d as Map,
                                    );
                                    final mId = dMap['mahasiswa_id'];
                                    if (mId is int &&
                                        !combinedRoster.any(
                                          (r) => r['id'] == mId,
                                        )) {
                                      final mhs =
                                          dMap['mahasiswa']
                                              as Map<String, dynamic>?;
                                      combinedRoster.add({
                                        'id': mId,
                                        'name':
                                            mhs?['name']?.toString() ??
                                            'Mahasiswa',
                                        'nim':
                                            mhs?['nim_nidn']?.toString() ?? '-',
                                        'status':
                                            dMap['status']?.toString() ??
                                            'hadir',
                                      });
                                    }
                                  }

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
                                                color: isOpen
                                                    ? const Color(0xFFDCFCE7)
                                                    : const Color(0xFFF1F5F9),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isOpen
                                                        ? Icons.circle
                                                        : Icons.lock_outline,
                                                    size: 8,
                                                    color: isOpen
                                                        ? const Color(
                                                            0xFF15803D,
                                                          )
                                                        : const Color(
                                                            0xFF64748B,
                                                          ),
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    isOpen
                                                        ? 'SESI DIBUKA'
                                                        : 'SESI DITUTUP',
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
                                                ],
                                              ),
                                            ),
                                            const Spacer(),
                                            TextButton(
                                              onPressed: () =>
                                                  _toggleStatusSesi(
                                                    s['id'] as int,
                                                  ),
                                              style: TextButton.styleFrom(
                                                foregroundColor: isOpen
                                                    ? AppColors.statusRed
                                                    : AppColors.buttonPrimary,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                    ),
                                                minimumSize: Size.zero,
                                                tapTargetSize:
                                                    MaterialTapTargetSize
                                                        .shrinkWrap,
                                              ),
                                              child: Text(
                                                isOpen
                                                    ? 'Tutup Sesi'
                                                    : 'Buka Lagi',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          s['judul_sesi']?.toString() ??
                                              'Sesi Absensi',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.onboardingTitle,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Pertemuan ${s['pertemuan'] ?? 1} • ${s['tanggal'] ?? '-'}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: AppColors.onboardingSubtitle,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            _countPill(
                                              'Hadir: ${s['jumlah_hadir'] ?? 0}',
                                              const Color(0xFF059669),
                                            ),
                                            const SizedBox(width: 8),
                                            _countPill(
                                              'Izin/Sakit: ${s['jumlah_izin'] ?? 0}',
                                              const Color(0xFF2563EB),
                                            ),
                                          ],
                                        ),
                                        if (combinedRoster.isNotEmpty) ...[
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                              vertical: 12,
                                            ),
                                            child: Divider(
                                              height: 1,
                                              color: Color(0xFFF1F5F9),
                                            ),
                                          ),
                                          Text(
                                            'Daftar Mahasiswa (ketuk status untuk ubah)',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  AppColors.onboardingSubtitle,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          ...combinedRoster.map((r) {
                                            final st = r['status'] as String;
                                            final color = _statusColor(st);
                                            final label = st == 'belum'
                                                ? 'BELUM ABSEN'
                                                : st.toUpperCase();
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8,
                                              ),
                                              child: Row(
                                                children: [
                                                  CircleAvatar(
                                                    radius: 15,
                                                    backgroundColor: color
                                                        .withValues(
                                                          alpha: 0.12,
                                                        ),
                                                    child: Text(
                                                      (r['name'] as String)
                                                              .isNotEmpty
                                                          ? (r['name']
                                                                    as String)[0]
                                                                .toUpperCase()
                                                          : 'M',
                                                      style:
                                                          GoogleFonts.plusJakartaSans(
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: color,
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          r['name'] as String,
                                                          style:
                                                              GoogleFonts.plusJakartaSans(
                                                                fontSize: 12.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: AppColors
                                                                    .onboardingTitle,
                                                              ),
                                                        ),
                                                        Text(
                                                          'NIM ${r['nim']}',
                                                          style:
                                                              GoogleFonts.plusJakartaSans(
                                                                fontSize: 11,
                                                                color: AppColors
                                                                    .onboardingSubtitle,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  InkWell(
                                                    onTap: () =>
                                                        _setStudentStatus(
                                                          s['id'] as int,
                                                          r['id'] as int,
                                                          r['name'] as String,
                                                          st,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 10,
                                                            vertical: 5,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: color.withValues(
                                                          alpha: 0.12,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        label,
                                                        style:
                                                            GoogleFonts.plusJakartaSans(
                                                              fontSize: 10.5,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color: color,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }),
                                        ],
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
              ),
              if (widget.mataKuliahId != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _bukaSesiBaru,
                      icon: const Icon(Icons.add_task_rounded),
                      label: Text(
                        'Buka Sesi Absensi Baru',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPrimary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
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

  Widget _countPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
