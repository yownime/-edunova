import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import 'detail_materi_screen.dart';

class MateriModel {
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
  final String description;
  final List<String> discussionPoints;
  final String? linkUrl;

  const MateriModel({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.icon,
    required this.description,
    required this.discussionPoints,
    this.linkUrl,
  });
}

class MateriScreen extends StatefulWidget {
  final bool showBackButton;
  final String initialCategory;

  const MateriScreen({
    super.key,
    this.showBackButton = true,
    this.initialCategory = 'Semua',
  });

  @override
  State<MateriScreen> createState() => _MateriScreenState();
}

class _MateriScreenState extends State<MateriScreen> {
  bool _loading = true;
  List<dynamic> _items = [];

  @override
  void initState() {
    super.initState();
    _loadMateri();
  }

  Future<void> _loadMateri() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.instance.get('/materi');
      if (!mounted) return;
      setState(() => _items = List<dynamic>.from(res['data'] ?? []));
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openMaterialLink(String? url) async {
    final resolved = ApiService.instance.resolveAssetUrl(url);
    final uri = resolved != null ? Uri.tryParse(resolved) : null;
    if (uri != null) {
      try {
        final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (ok) return;
      } catch (_) {}
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Materi belum memiliki tautan atau tidak dapat dibuka.'),
        ),
      );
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
                      'Materi Perkuliahan',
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
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadMateri,
                        child: _items.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: [
                                  Text(
                                    'Belum ada materi untuk kelas Anda. Pastikan Anda sudah bergabung ke mata kuliah di menu Gabung Kelas.',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: AppColors.onboardingSubtitle,
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(24),
                                itemCount: _items.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final m = _items[index];
                                  final mk =
                                      m['mata_kuliah'] as Map<String, dynamic>?;
                                  final link = ApiService.instance
                                      .resolveAssetUrl(
                                        (m['download_url'] ??
                                                m['file_path'] ??
                                                m['link_url'])
                                            ?.toString(),
                                      );
                            final courseName =
                                mk?['nama_mata_kuliah']?.toString() ??
                                'Mata Kuliah';
                            final judul = m['judul']?.toString() ?? '-';
                            final deskripsi =
                                m['deskripsi']?.toString() ??
                                'Materi perkuliahan.';
                            return InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailMateriScreen(
                                      materi: MateriModel(
                                        title: judul,
                                        subtitle:
                                            '$courseName • Pertemuan ${m['pertemuan'] ?? 1}',
                                        category: courseName,
                                        icon: Icons.menu_book_rounded,
                                        description: deskripsi,
                                        discussionPoints: [
                                          if (link != null && link.isNotEmpty)
                                            'Tautan: $link',
                                          'Pertemuan ke-${m['pertemuan'] ?? 1}',
                                        ],
                                        linkUrl: link,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.cardBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mk?['nama_mata_kuliah']?.toString() ??
                                        'Mata Kuliah',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.buttonPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    m['judul']?.toString() ?? '-',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onboardingTitle,
                                    ),
                                  ),
                                  if (m['deskripsi'] != null) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      m['deskripsi'].toString(),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        color: AppColors.onboardingSubtitle,
                                      ),
                                    ),
                                  ],
                                  if (link != null && link.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton.icon(
                                        onPressed: () =>
                                            _openMaterialLink(link),
                                        icon: const Icon(
                                          Icons.open_in_new_rounded,
                                          size: 16,
                                        ),
                                        label: const Text('Buka Materi'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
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
