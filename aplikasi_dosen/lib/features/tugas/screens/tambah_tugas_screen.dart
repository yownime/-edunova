import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_text_field.dart';

class TambahTugasScreen extends StatefulWidget {
  final int? initialCourseId;

  const TambahTugasScreen({super.key, this.initialCourseId});

  @override
  State<TambahTugasScreen> createState() => _TambahTugasScreenState();
}

class _TambahTugasScreenState extends State<TambahTugasScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  DateTime _deadline = DateTime.now().add(const Duration(days: 7));

  List<dynamic> _courses = [];
  int? _selectedCourseId;
  PlatformFile? _selectedFile;
  bool _pickingFile = false;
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
          final hasMatch =
              widget.initialCourseId != null &&
              list.any((c) => c['id'] == widget.initialCourseId);
          _selectedCourseId = hasMatch
              ? widget.initialCourseId
              : list.first['id'] as int;
        }
      });
    } catch (_) {}
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _deadline = picked);
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickFile() async {
    setState(() => _pickingFile = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const [
          'pdf',
          'doc',
          'docx',
          'ppt',
          'pptx',
          'xls',
          'xlsx',
          'jpg',
          'jpeg',
          'png',
        ],
      );
      if (!mounted || result.isEmpty) return;
      final file = result.single;
      final size = file.lengthSync() ?? await file.length() ?? 0;
      if (!mounted) return;
      if (size > 10 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ukuran file maksimal 10 MB')),
        );
        return;
      }
      setState(() => _selectedFile = file);
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih file: ${e.message ?? e.code}')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingFile = false);
    }
  }

  Future<void> _simpanTugas() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCourseId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Pilih mata kuliah dulu')));
      return;
    }

    setState(() => _saving = true);
    try {
      if (_selectedFile != null) {
        File? ioFile;
        Uint8List? bytes;
        if (!kIsWeb && _selectedFile!.path != null) {
          ioFile = File(_selectedFile!.path!);
        } else {
          bytes = await _selectedFile!.readAsBytes();
        }
        await ApiService.instance.postMultipart(
          '/tugas',
          fields: {
            'judul': _judulController.text.trim(),
            'deskripsi': _deskripsiController.text.trim(),
            'deadline': _formatDate(_deadline),
            'mata_kuliah_id': _selectedCourseId.toString(),
          },
          file: ioFile,
          fileBytes: bytes,
          fileName: _selectedFile!.name,
        );
      } else {
        await ApiService.instance.post('/tugas', {
          'judul': _judulController.text.trim(),
          'deskripsi': _deskripsiController.text.trim(),
          'deadline': _formatDate(_deadline),
          'mata_kuliah_id': _selectedCourseId,
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas disimpan & Push Notif dikirim ke Mahasiswa!'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal simpan tugas: $e')));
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
                      'Tambah Tugas',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<int>(
                          initialValue: _selectedCourseId,
                          decoration: const InputDecoration(
                            labelText: 'Mata Kuliah',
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
                          onChanged: (v) =>
                              setState(() => _selectedCourseId = v),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Judul Tugas',
                          hint: 'Contoh: Tugas 4 - Implementasi Midtrans',
                          controller: _judulController,
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Judul wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Deskripsi / Instruksi',
                          hint: 'Tuliskan detail instruksi tugas...',
                          controller: _deskripsiController,
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Deskripsi wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _pickDeadline,
                          icon: const Icon(Icons.calendar_today_rounded),
                          label: Text('Batas Waktu: ${_formatDate(_deadline)}'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(48),
                          ),
                        ),
                        const SizedBox(height: 14),
                        InkWell(
                          onTap: _pickingFile ? null : _pickFile,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _selectedFile != null
                                    ? AppColors.statusGreen
                                    : Colors.blueGrey.shade200,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _selectedFile != null
                                      ? Icons.check_circle_rounded
                                      : Icons.upload_file_rounded,
                                  color: _selectedFile != null
                                      ? AppColors.statusGreen
                                      : AppColors.buttonPrimary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _selectedFile != null
                                        ? _selectedFile!.name
                                        : 'Lampiran Soal / Panduan (Opsional, maks 10 MB)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      fontWeight: _selectedFile != null
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: AppColors.onboardingTitle,
                                    ),
                                  ),
                                ),
                                if (_selectedFile != null)
                                  IconButton(
                                    onPressed: () =>
                                        setState(() => _selectedFile = null),
                                    icon: const Icon(Icons.close, size: 18),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _saving ? null : _simpanTugas,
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
                                    'Simpan & Publikasikan Tugas',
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
