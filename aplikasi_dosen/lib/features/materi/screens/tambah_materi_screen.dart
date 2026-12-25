import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';

class TambahMateriScreen extends StatefulWidget {
  final String? initialCourse;

  const TambahMateriScreen({super.key, this.initialCourse});

  @override
  State<TambahMateriScreen> createState() => _TambahMateriScreenState();
}

class _TambahMateriScreenState extends State<TambahMateriScreen> {
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _linkController = TextEditingController();
  final _pertemuanController = TextEditingController(text: '1');

  List<dynamic> _courses = [];
  int? _selectedCourseId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    _linkController.dispose();
    _pertemuanController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    try {
      final res = await ApiService.instance.get('/mata-kuliah');
      final list = List<dynamic>.from(res['data'] ?? []);
      if (!mounted) return;
      setState(() {
        _courses = list;
        if (list.isNotEmpty) {
          _selectedCourseId = list.first['id'] as int;
        }
      });
    } catch (_) {}
  }

  Future<void> _unggahMateri() async {
    if (_selectedCourseId == null || _judulController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih mata kuliah dan isi judul materi')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ApiService.instance.post('/materi', {
        'mata_kuliah_id': _selectedCourseId,
        'judul': _judulController.text.trim(),
        'deskripsi': _deskripsiController.text.trim(),
        'pertemuan': int.tryParse(_pertemuanController.text.trim()) ?? 1,
        'link_url': _linkController.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Materi berhasil diunggah & Push Notif dikirim!'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal unggah materi: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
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
                      'Tambah Materi',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: _selectedCourseId,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Mata Kuliah',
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
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _selectedCourseId = v),
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Judul Materi',
                        hint: 'Pertemuan 5 - Arsitektur REST API',
                        controller: _judulController,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Pertemuan Ke-',
                        hint: '1',
                        controller: _pertemuanController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Link Materi / PDF URL',
                        hint: 'https://...',
                        controller: _linkController,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        label: 'Deskripsi Singkat',
                        hint: 'Ringkasan isi materi perkuliahan',
                        controller: _deskripsiController,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _unggahMateri,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _saving
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  'Simpan & Publikasikan Materi',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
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
