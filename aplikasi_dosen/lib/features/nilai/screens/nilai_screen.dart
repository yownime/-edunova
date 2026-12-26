import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';

class NilaiScreen extends StatefulWidget {
  final bool showBackButton;

  const NilaiScreen({super.key, this.showBackButton = true});

  @override
  State<NilaiScreen> createState() => _NilaiScreenState();
}

class _NilaiScreenState extends State<NilaiScreen> {
  bool _loading = true;
  List<dynamic> _submissions = [];

  @override
  void initState() {
    super.initState();
    _loadSubmissions();
  }

  Future<void> _loadSubmissions() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.instance.get('/pengumpulan/dosen');
      if (!mounted) return;
      setState(() => _submissions = List<dynamic>.from(res['data'] ?? []));
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _showGradeDialog(Map<String, dynamic> sub) async {
    final nilaiCtrl = TextEditingController(
      text: sub['nilai'] != null ? '${sub['nilai']}' : '',
    );
    final feedbackCtrl = TextEditingController(
      text: sub['feedback']?.toString() ?? '',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Beri Nilai • ${sub['mahasiswa']?['name'] ?? 'Mahasiswa'}',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nilaiCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nilai (0 - 100)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: feedbackCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan / Feedback',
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
            child: const Text('Simpan Nilai'),
          ),
        ],
      ),
    );

    if (ok != true) return;
    final parsed = double.tryParse(nilaiCtrl.text.trim());
    if (parsed == null || parsed < 0 || parsed > 100) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Masukkan nilai valid (0 - 100)')),
        );
      }
      return;
    }

    try {
      await ApiService.instance.put('/pengumpulan/${sub['id']}/nilai', {
        'nilai': parsed,
        'feedback': feedbackCtrl.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nilai disimpan & Push Notif dikirim ke Mahasiswa!'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      _loadSubmissions();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal simpan nilai: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sudahDinilai =
        _submissions.where((s) => s['nilai'] != null).length;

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
                          Icons.arrow_back,
                          color: AppColors.onboardingTitle,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 14),
                    ],
                    Text(
                      'Penilaian Tugas Mahasiswa',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18.0,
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
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.buttonPrimary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '$sudahDinilai dari ${_submissions.length} pengumpulan sudah dinilai',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadSubmissions,
                        child: _submissions.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: [
                                  Text(
                                    'Belum ada pengumpulan tugas mahasiswa.',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: AppColors.onboardingSubtitle,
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
                                itemCount: _submissions.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final sub = Map<String, dynamic>.from(
                                    _submissions[index] as Map,
                                  );
                                  final mhs =
                                      sub['mahasiswa'] as Map<String, dynamic>?;
                                  final tugas =
                                      sub['tugas'] as Map<String, dynamic>?;
                                  final mk =
                                      tugas?['mata_kuliah']
                                          as Map<String, dynamic>?;
                                  final nilai = sub['nilai'];

                                  return Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppColors.cardBg,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    mhs?['name']?.toString() ??
                                                        'Mahasiswa',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: AppColors
                                                              .onboardingTitle,
                                                        ),
                                                  ),
                                                  Text(
                                                    '${tugas?['judul'] ?? '-'} • ${mk?['nama_mata_kuliah'] ?? '-'}',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          fontSize: 12,
                                                          color: AppColors
                                                              .onboardingSubtitle,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            ElevatedButton(
                                              onPressed: () =>
                                                  _showGradeDialog(sub),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: nilai != null
                                                    ? AppColors.statusGreen
                                                    : AppColors.buttonPrimary,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 8,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                              child: Text(
                                                nilai != null
                                                    ? 'Nilai: $nilai'
                                                    : 'Beri Nilai',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (sub['jawaban'] != null &&
                                            sub['jawaban']
                                                .toString()
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Text(
                                            'Catatan: ${sub['jawaban']}',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              color:
                                                  AppColors.onboardingSubtitle,
                                            ),
                                          ),
                                        ],
                                        if (ApiService.instance.resolveAssetUrl(
                                                sub['file_tugas']?.toString(),
                                              ) !=
                                              null) ...[
                                          const SizedBox(height: 6),
                                          InkWell(
                                            onTap: () async {
                                              final resolved = ApiService.instance
                                                  .resolveAssetUrl(
                                                    sub['file_tugas']?.toString(),
                                                  );
                                              final uri = resolved != null
                                                  ? Uri.tryParse(resolved)
                                                  : null;
                                              if (uri != null) {
                                                try {
                                                  final ok = await launchUrl(
                                                    uri,
                                                    mode: LaunchMode
                                                        .externalApplication,
                                                  );
                                                  if (ok) return;
                                                } catch (_) {}
                                              }
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Lampiran gagal dibuka. Pastikan aplikasi pembuka file/browser tersedia.',
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                            child: Text(
                                              'Buka Lampiran File Tugas →',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.linkBlue,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (sub['feedback'] != null &&
                                            sub['feedback']
                                                .toString()
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            'Feedback: ${sub['feedback']}',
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
}
