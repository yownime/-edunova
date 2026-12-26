import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';
import 'kumpulkan_tugas_screen.dart';

class TugasModel {
  final int id;
  final String title;
  final String deadline;
  final String status;
  final String course;
  final String description;
  final String? feedback;
  final String? attachmentUrl;

  const TugasModel({
    required this.id,
    required this.title,
    required this.deadline,
    required this.status,
    required this.course,
    required this.description,
    this.feedback,
    this.attachmentUrl,
  });
}

class TugasScreen extends StatefulWidget {
  final bool showBackButton;

  const TugasScreen({super.key, this.showBackButton = true});

  @override
  State<TugasScreen> createState() => _TugasScreenState();
}

class _TugasScreenState extends State<TugasScreen> {
  int _selectedTabIndex = 0; // 0 = Aktif, 1 = Selesai
  bool _loading = true;
  List<TugasModel> _tugasAktif = [];
  List<TugasModel> _tugasSelesai = [];

  @override
  void initState() {
    super.initState();
    _loadTugas();
  }

  Future<void> _loadTugas() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.instance.get('/tugas');
      final list = List<dynamic>.from(res['data'] ?? []);
      final aktif = <TugasModel>[];
      final selesai = <TugasModel>[];

      for (final raw in list) {
        final t = Map<String, dynamic>.from(raw as Map);
        final mk = t['mata_kuliah'] as Map<String, dynamic>?;
        final sub = t['pengumpulan_saya'] as Map<String, dynamic>?;
        final model = TugasModel(
          id: t['id'] as int,
          title: t['judul']?.toString() ?? '-',
          deadline: 'Batas: ${t['deadline'] ?? '-'}',
          status: sub == null
              ? 'Belum dikumpulkan'
              : (sub['nilai'] != null
                    ? 'Nilai ${sub['nilai']}'
                    : 'Diserahkan'),
          course: mk?['nama_mata_kuliah']?.toString() ?? 'Kuliah',
          description: t['deskripsi']?.toString() ?? '',
          feedback: sub?['feedback']?.toString(),
          attachmentUrl: ApiService.instance.resolveAssetUrl(
            t['file_lampiran']?.toString(),
          ),
        );

        if (sub == null) {
          aktif.add(model);
        } else {
          selesai.add(model);
        }
      }

      if (!mounted) return;
      setState(() {
        _tugasAktif = aktif;
        _tugasSelesai = selesai;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openSubmissionPage(TugasModel tugas) async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => KumpulkanTugasScreen(tugas: tugas)),
    );
    if (submitted == true) {
      _loadTugas();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentList = _selectedTabIndex == 0 ? _tugasAktif : _tugasSelesai;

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
                      'Daftar Tugas',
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
                child: Row(
                  children: [
                    Expanded(
                      child: _tabButton(
                        label: 'Aktif (${_tugasAktif.length})',
                        active: _selectedTabIndex == 0,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _tabButton(
                        label: 'Selesai (${_tugasSelesai.length})',
                        active: _selectedTabIndex == 1,
                        onTap: () => setState(() => _selectedTabIndex = 1),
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
                        onRefresh: _loadTugas,
                        child: currentList.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: [
                                  Text(
                                    _selectedTabIndex == 0
                                        ? 'Semua tugas sudah dikumpulkan!'
                                        : 'Belum ada tugas yang dikumpulkan.',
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
                                itemCount: currentList.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = currentList[index];
                                  return InkWell(
                                    onTap: _selectedTabIndex == 0
                                        ? () => _openSubmissionPage(item)
                                        : null,
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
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
                                              Container(
                                                width: 44,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color:
                                                      AppColors.buttonPrimary,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: const Icon(
                                                  Icons.assignment_outlined,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.title,
                                                      style:
                                                          GoogleFonts.plusJakartaSans(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            color: AppColors
                                                                .onboardingTitle,
                                                          ),
                                                    ),
                                                    Text(
                                                      '${item.course} • ${item.deadline}',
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
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                item.status,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          _selectedTabIndex == 0
                                                          ? AppColors.statusRed
                                                          : AppColors
                                                                .statusGreen,
                                                    ),
                                              ),
                                              if (_selectedTabIndex == 0)
                                                Text(
                                                  'Kumpulkan →',
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: AppColors
                                                            .buttonPrimary,
                                                      ),
                                                ),
                                            ],
                                          ),
                                          if (_selectedTabIndex == 1 &&
                                              item.feedback != null &&
                                              item.feedback!.isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            Text(
                                              'Feedback Dosen: ${item.feedback}',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                color: AppColors.buttonPrimary,
                                                fontWeight: FontWeight.w600,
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

  Widget _tabButton({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.buttonPrimary : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppColors.onboardingTitle,
          ),
        ),
      ),
    );
  }
}
