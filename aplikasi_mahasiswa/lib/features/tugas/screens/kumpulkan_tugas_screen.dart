import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import 'tugas_screen.dart';

class KumpulkanTugasScreen extends StatefulWidget {
  final TugasModel tugas;

  const KumpulkanTugasScreen({super.key, required this.tugas});

  @override
  State<KumpulkanTugasScreen> createState() => _KumpulkanTugasScreenState();
}

class _KumpulkanTugasScreenState extends State<KumpulkanTugasScreen> {
  static const int _maxFileSize = 10 * 1024 * 1024;
  final _catatanController = TextEditingController();
  PlatformFile? _selectedFile;
  bool _isPickingFile = false;
  bool _submitting = false;

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    setState(() => _isPickingFile = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx', 'xls', 'xlsx'],
      );
      if (!mounted || result.isEmpty) return;

      final file = result.single;
      final fileSize = file.lengthSync() ?? await file.length() ?? 0;
      if (!mounted) return;
      if (fileSize > _maxFileSize) {
        _showMessage('Ukuran file maksimal 10 MB');
        return;
      }

      setState(() => _selectedFile = file);
    } on PlatformException catch (error) {
      _showMessage('File tidak dapat dipilih: ${error.message ?? error.code}');
    } finally {
      if (mounted) setState(() => _isPickingFile = false);
    }
  }

  Future<void> _submit() async {
    if (_selectedFile == null && _catatanController.text.trim().isEmpty) {
      _showMessage('Pilih file atau isi catatan jawaban terlebih dahulu');
      return;
    }

    setState(() => _submitting = true);
    try {
      File? ioFile;
      Uint8List? bytes;
      if (!kIsWeb && _selectedFile?.path != null) {
        ioFile = File(_selectedFile!.path!);
      } else if (_selectedFile != null) {
        bytes = await _selectedFile!.readAsBytes();
      }

      await ApiService.instance.postMultipart(
        '/pengumpulan',
        fields: {
          'tugas_id': widget.tugas.id.toString(),
          'jawaban': _catatanController.text.trim(),
        },
        file: ioFile,
        fileBytes: bytes,
        fileName: _selectedFile?.name,
      );

      if (!mounted) return;
      _showMessage('Tugas dikumpulkan ke MySQL & notifikasi dikirim ke Dosen!');
      Navigator.pop(context, true);
    } catch (e) {
      _showMessage('Gagal mengumpulkan tugas: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.plusJakartaSans()),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Kumpul Tugas',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.tugas.title,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                color: AppColors.onboardingTitle,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.tugas.course} • ${widget.tugas.deadline}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: AppColors.onboardingSubtitle,
                              ),
                            ),
                            if (widget.tugas.description.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                widget.tugas.description,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  color: AppColors.onboardingSubtitle,
                                ),
                              ),
                            ],
                            if (widget.tugas.attachmentUrl != null &&
                                widget.tugas.attachmentUrl!.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final uri = Uri.tryParse(
                                    widget.tugas.attachmentUrl!,
                                  );
                                  if (uri != null) {
                                    try {
                                      final ok = await launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                      if (ok) return;
                                    } catch (_) {}
                                  }
                                  _showMessage(
                                    'Lampiran soal gagal dibuka di perangkat ini.',
                                  );
                                },
                                icon: const Icon(
                                  Icons.attachment_rounded,
                                  size: 18,
                                ),
                                label: const Text('Unduh / Buka Lampiran Soal'),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: _isPickingFile ? null : _pickFile,
                        icon: const Icon(Icons.upload_file_rounded),
                        label: Text(
                          _selectedFile != null
                              ? 'File: ${_selectedFile!.name}'
                              : 'Pilih File Tugas (PDF/DOCX/XLSX)',
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Jawaban / Catatan untuk Dosen',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onboardingTitle,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _catatanController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: 'Tulis ringkasan jawaban atau catatan...',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _submitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _submitting
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : Text(
                                  'Kirim Tugas',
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
