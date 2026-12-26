import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';

class GabungKelasScreen extends StatefulWidget {
  const GabungKelasScreen({super.key});

  @override
  State<GabungKelasScreen> createState() => _GabungKelasScreenState();
}

class _GabungKelasScreenState extends State<GabungKelasScreen> {
  final _searchCtrl = TextEditingController();
  int? _selectedSemester;
  bool _loading = false;
  bool _submitting = false;
  bool _changed = false;
  List<dynamic> _catalog = [];

  static const _semesters = [1, 2, 3, 4, 5, 6, 7, 8];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectSemester(int? semester) async {
    setState(() {
      _selectedSemester = semester;
      _loading = true;
    });
    try {
      final path = (semester == null || semester == 0)
          ? '/mata-kuliah/tersedia'
          : '/mata-kuliah/tersedia?semester=$semester';
      final res = await ApiService.instance.get(path);
      if (!mounted) return;
      setState(() => _catalog = List<dynamic>.from(res['data'] ?? []));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat daftar kelas: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _enroll(int id, String name) async {
    setState(() => _submitting = true);
    try {
      await ApiService.instance.post('/mata-kuliah/join', {
        'mata_kuliah_id': id,
      });
      if (!mounted) return;
      _changed = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berhasil enroll kelas $name'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      await _selectSemester(_selectedSemester);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal enroll kelas: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _leaveClass(int id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Keluar dari Kelas?',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Anda akan keluar dari kelas "$name". Jadwal, materi, dan tugas kelas ini tidak lagi ditampilkan di dashboard Anda.',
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
            child: const Text('Keluar Kelas'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _submitting = true);
    try {
      await ApiService.instance.delete('/mata-kuliah/$id/leave');
      if (!mounted) return;
      _changed = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Anda keluar dari kelas $name')),
      );
      await _selectSemester(_selectedSemester);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal keluar kelas: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _semesterChip(String label, int value) {
    final selected = _selectedSemester == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        backgroundColor: const Color(0xFFF8FAFC),
        selectedColor: AppColors.buttonPrimary,
        side: BorderSide(
          color: selected ? AppColors.buttonPrimary : const Color(0xFFE2E8F0),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : AppColors.onboardingTitle,
        ),
        onSelected: (_) => _selectSemester(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = _catalog.where((c) {
      if (q.isEmpty) return true;
      final nama = (c['nama_mata_kuliah'] ?? '').toString().toLowerCase();
      final kode = (c['kode_mata_kuliah'] ?? '').toString().toLowerCase();
      final dosen = (c['dosen']?['name'] ?? '').toString().toLowerCase();
      return nama.contains(q) || kode.contains(q) || dosen.contains(q);
    }).toList();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _changed);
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context, _changed),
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
                              'Enroll Kelas (KRS)',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.onboardingTitle,
                              ),
                            ),
                            Text(
                              'Pilih semester lalu ambil mata kuliah yang diikuti',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.onboardingSubtitle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF203A82).withValues(alpha: 0.05),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Pilih Semester',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onboardingTitle,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _semesterChip('Semua', 0),
                              ..._semesters.map(
                                (s) => _semesterChip('Semester $s', s),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (_selectedSemester != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Cari mata kuliah atau nama dosen...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.buttonPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Text(
                      _selectedSemester == 0
                          ? 'Semua Kelas Tersedia (${filtered.length})'
                          : 'Kelas Semester $_selectedSemester (${filtered.length})',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],

                Expanded(
                  child: _selectedSemester == null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.school_outlined,
                                    size: 50,
                                    color: AppColors.buttonPrimary.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Pilih Semester Terlebih Dahulu',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onboardingTitle,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tap salah satu semester di atas untuk melihat daftar mata kuliah yang tersedia.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.5,
                                      color: AppColors.onboardingSubtitle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : _loading
                      ? const Center(child: CircularProgressIndicator())
                      : RefreshIndicator(
                          onRefresh: () => _selectSemester(_selectedSemester),
                          child: filtered.isEmpty
                              ? ListView(
                                  padding: const EdgeInsets.all(24),
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      child: Text(
                                        _selectedSemester == 0
                                            ? 'Belum ada kelas yang tersedia.'
                                            : 'Belum ada kelas dibuka pada Semester $_selectedSemester.',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.plusJakartaSans(
                                          color: AppColors.onboardingSubtitle,
                                        ),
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
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (context, index) {
                                    final mk = filtered[index];
                                    final id = mk['id'] as int;
                                    final nama =
                                        mk['nama_mata_kuliah']?.toString() ??
                                        '-';
                                    final kode =
                                        mk['kode_mata_kuliah']?.toString() ??
                                        '-';
                                    final semester = mk['semester'] ?? '-';
                                    final sks = mk['sks'] ?? 3;
                                    final dosen =
                                        mk['dosen']?['name']?.toString() ?? '-';
                                    final hari = mk['hari']?.toString() ?? '-';
                                    final jam = mk['jam']?.toString() ?? '-';
                                    final ruangan =
                                        mk['ruangan']?.toString() ?? '-';
                                    final mhsCount =
                                        mk['mahasiswas_count'] ?? 0;
                                    final deskripsi =
                                        mk['deskripsi']?.toString() ?? '';
                                    final joined = mk['sudah_gabung'] == true;

                                    return Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                          color: joined
                                              ? const Color(0xFF86EFAC)
                                              : const Color(0xFFE2E8F0),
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
                                                      .withValues(alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  kode,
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
                                                  'Smt $semester • $sks SKS',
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
                                              if (joined)
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 9,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFDCFCE7,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    'TERDAFTAR',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color: const Color(
                                                            0xFF15803D,
                                                          ),
                                                        ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            nama,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.onboardingTitle,
                                            ),
                                          ),
                                          if (deskripsi.isNotEmpty) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              deskripsi,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                    fontSize: 12,
                                                    color: AppColors
                                                        .onboardingSubtitle,
                                                  ),
                                            ),
                                          ],
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.person_outline_rounded,
                                                size: 15,
                                                color: AppColors.buttonPrimary,
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  dosen,
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: AppColors
                                                            .onboardingTitle,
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
                                                color: AppColors
                                                    .onboardingSubtitle,
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  '$hari, $jam • $ruangan',
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        color: AppColors
                                                            .onboardingSubtitle,
                                                      ),
                                                ),
                                              ),
                                              Text(
                                                '$mhsCount Mhs',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: const Color(
                                                        0xFF059669,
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
                                          SizedBox(
                                            width: double.infinity,
                                            height: 44,
                                            child: joined
                                                ? OutlinedButton.icon(
                                                    onPressed: _submitting
                                                        ? null
                                                        : () => _leaveClass(
                                                            id,
                                                            nama,
                                                          ),
                                                    icon: const Icon(
                                                      Icons.logout_rounded,
                                                      size: 17,
                                                    ),
                                                    label: const Text(
                                                      'Keluar dari Kelas',
                                                    ),
                                                    style: OutlinedButton.styleFrom(
                                                      foregroundColor:
                                                          AppColors.statusRed,
                                                      side: const BorderSide(
                                                        color:
                                                            AppColors.statusRed,
                                                      ),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12,
                                                                ),
                                                          ),
                                                    ),
                                                  )
                                                : ElevatedButton.icon(
                                                    onPressed: _submitting
                                                        ? null
                                                        : () =>
                                                            _enroll(id, nama),
                                                    icon: const Icon(
                                                      Icons.add_circle_outline,
                                                      size: 18,
                                                    ),
                                                    label: Text(
                                                      'Enroll Kelas Ini',
                                                      style:
                                                          GoogleFonts.plusJakartaSans(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                    ),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: AppColors
                                                          .buttonPrimary,
                                                      foregroundColor:
                                                          Colors.white,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12,
                                                                ),
                                                          ),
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
      ),
    );
  }
}
