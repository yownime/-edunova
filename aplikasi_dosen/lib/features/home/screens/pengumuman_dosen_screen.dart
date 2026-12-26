import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';

class PengumumanDosenScreen extends StatefulWidget {
  final int? initialMataKuliahId;
  final String? className;

  const PengumumanDosenScreen({
    super.key,
    this.initialMataKuliahId,
    this.className,
  });

  @override
  State<PengumumanDosenScreen> createState() => _PengumumanDosenScreenState();
}

class _PengumumanDosenScreenState extends State<PengumumanDosenScreen> {
  final _judulController = TextEditingController();
  final _isiController = TextEditingController();
  bool _saving = false;
  bool _loading = true;
  List<dynamic> _courses = [];
  int? _selectedCourseId;
  List<dynamic> _list = [];

  @override
  void initState() {
    super.initState();
    _selectedCourseId = widget.initialMataKuliahId;
    _loadInitial();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() => _loading = true);
    try {
      final courseRes = await ApiService.instance.get('/mata-kuliah');
      final courses = List<dynamic>.from(courseRes['data'] ?? []);
      int? selected = _selectedCourseId;
      if (selected == null && courses.isNotEmpty) {
        selected = courses.first['id'] as int;
      }

      final path = widget.initialMataKuliahId != null
          ? '/pengumuman?mata_kuliah_id=${widget.initialMataKuliahId}'
          : '/pengumuman';
      final res = await ApiService.instance.get(path);
      if (!mounted) return;
      setState(() {
        _courses = courses;
        _selectedCourseId = selected;
        _list = List<dynamic>.from(res['data'] ?? []);
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadPengumuman() async {
    try {
      final path = widget.initialMataKuliahId != null
          ? '/pengumuman?mata_kuliah_id=${widget.initialMataKuliahId}'
          : '/pengumuman';
      final res = await ApiService.instance.get(path);
      if (!mounted) return;
      setState(() => _list = List<dynamic>.from(res['data'] ?? []));
    } catch (_) {}
  }

  Future<void> _simpanPengumuman() async {
    if (_selectedCourseId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kelas terlebih dahulu untuk membuat pengumuman'),
        ),
      );
      return;
    }

    if (_judulController.text.trim().isEmpty ||
        _isiController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul dan isi pengumuman wajib diisi')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService.instance.post('/pengumuman', {
        'mata_kuliah_id': _selectedCourseId,
        'judul': _judulController.text.trim(),
        'isi': _isiController.text.trim(),
        'kategori': 'akademik',
      });
      if (!mounted) return;
      _judulController.clear();
      _isiController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pengumuman kelas terkirim ke seluruh mahasiswa di kelas!',
          ),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      await _loadPengumuman();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.className != null
        ? 'Pengumuman • ${widget.className}'
        : 'Pengumuman Kelas';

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
                    Expanded(
                      child: Text(
                        titleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_loading && _courses.isEmpty)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4E5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.orange.shade300),
                          ),
                          child: Text(
                            'Belum ada kelas yang ditugaskan kepada Anda oleh Admin Akademik.',
                            style: GoogleFonts.plusJakartaSans(fontSize: 12),
                          ),
                        )
                      else ...[
                        DropdownButtonFormField<int>(
                          initialValue: _selectedCourseId,
                          decoration: const InputDecoration(
                            labelText: 'Target Kelas',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(),
                          ),
                          items: _courses
                              .map(
                                (c) => DropdownMenuItem<int>(
                                  value: c['id'] as int,
                                  child: Text(
                                    '${c['kode_mata_kuliah']} - ${c['nama_mata_kuliah']}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedCourseId = v),
                        ),
                        const SizedBox(height: 14),
                      ],
                      CustomTextField(
                        label: 'Judul Pengumuman',
                        hint: 'Contoh: Jadwal Kuis Pertemuan 5',
                        controller: _judulController,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Isi Pengumuman',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.0,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4B5563),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _isiController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Tulis info untuk mahasiswa di kelas ini...',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.inputBorder,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _simpanPengumuman,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Kirim Pengumuman Kelas',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Riwayat Pengumuman',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_loading)
                        const Center(child: CircularProgressIndicator())
                      else if (_list.isEmpty)
                        Text(
                          'Belum ada pengumuman.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: AppColors.onboardingSubtitle,
                          ),
                        )
                      else
                        ..._list.map((item) {
                          final mk =
                              item['mata_kuliah'] as Map<String, dynamic>?;
                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.cardBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (mk != null) ...[
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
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
                                  item['judul']?.toString() ?? '-',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onboardingTitle,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item['isi']?.toString() ?? '-',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    color: AppColors.onboardingSubtitle,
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
