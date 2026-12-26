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
        title: const Text('Keluar dari Kelas?'),
        content: Text(
          'Anda akan keluar dari kelas "$name". Jadwal, materi, dan tugas kelas ini tidak lagi ditampilkan di dashboard Anda.',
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
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context, _changed),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.onboardingTitle,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        'Enroll Kelas (Pilih Semester)',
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

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '1. Pilih Semester Terlebih Dahulu',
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
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: const Text('Semua'),
                                  selected: _selectedSemester == 0,
                                  onSelected: (_) => _selectSemester(0),
                                ),
                              ),
                              ..._semesters.map((s) {
                                final selected = _selectedSemester == s;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text('Semester $s'),
                                    selected: selected,
                                    selectedColor: AppColors.buttonPrimary,
                                    labelStyle: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.w600,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.onboardingTitle,
                                    ),
                                    onSelected: (_) => _selectSemester(s),
                                  ),
                                );
                              }),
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
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Cari mata kuliah atau nama dosen...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      _selectedSemester == 0
                          ? 'Semua Kelas (${filtered.length})'
                          : 'Kelas Semester $_selectedSemester (${filtered.length})',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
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
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.school_outlined,
                                  size: 54,
                                  color: AppColors.buttonPrimary.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Pilih Semester di atas untuk melihat daftar mata kuliah yang tersedia.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    color: AppColors.onboardingSubtitle,
                                  ),
                                ),
                              ],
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
                                    Text(
                                      _selectedSemester == 0
                                          ? 'Belum ada kelas yang tersedia.'
                                          : 'Belum ada kelas dibuka pada Semester $_selectedSemester.',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: AppColors.onboardingSubtitle,
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    4,
                                    24,
                                    24,
                                  ),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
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
                                    final jadwal =
                                        '${mk['hari'] ?? '-'}, ${mk['jam'] ?? '-'} • ${mk['ruangan'] ?? '-'}';
                                    final joined = mk['sudah_gabung'] == true;

                                    return Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBg,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '$kode • $nama',
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        fontSize: 13.5,
                                                        color: AppColors
                                                            .onboardingTitle,
                                                      ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Dosen: $dosen • Smt $semester ($sks SKS)',
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        color: AppColors
                                                            .onboardingSubtitle,
                                                      ),
                                                ),
                                                Text(
                                                  jadwal,
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 11.5,
                                                        color: AppColors
                                                            .onboardingSubtitle,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          joined
                                              ? OutlinedButton(
                                                  onPressed: _submitting
                                                      ? null
                                                      : () => _leaveClass(
                                                          id,
                                                          nama,
                                                        ),
                                                  style: OutlinedButton.styleFrom(
                                                    foregroundColor:
                                                        AppColors.statusRed,
                                                    side: const BorderSide(
                                                      color: AppColors.statusRed,
                                                    ),
                                                  ),
                                                  child: const Text('Keluar'),
                                                )
                                              : ElevatedButton(
                                                  onPressed: _submitting
                                                      ? null
                                                      : () => _enroll(id, nama),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .buttonPrimary,
                                                        foregroundColor:
                                                            Colors.white,
                                                      ),
                                                  child: const Text('Enroll'),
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
