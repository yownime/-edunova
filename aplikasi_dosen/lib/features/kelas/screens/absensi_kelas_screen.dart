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
    final ctrl = TextEditingController(
      text: 'Pertemuan ${_sessions.length + 1} - ${widget.className}',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buka Sesi Absensi'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Judul Sesi',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Buka Sesi'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ApiService.instance.post('/absensi', {
        'mata_kuliah_id': widget.mataKuliahId,
        'judul_sesi': ctrl.text.trim(),
        'pertemuan': _sessions.length + 1,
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
        ).showSnackBar(SnackBar(content: Text('Gagal: $e')));
      }
    }
  }

  Future<void> _toggleStatusSesi(int id) async {
    try {
      await ApiService.instance.put('/absensi/$id/tutup', {});
      _loadAbsensi();
    } catch (_) {}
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
                    Expanded(
                      child: Text(
                        'Absensi • ${widget.className}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onboardingTitle,
                        ),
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
                        onRefresh: _loadAbsensi,
                        child: _sessions.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: [
                                  Text(
                                    'Belum ada sesi absensi untuk kelas ini.',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: AppColors.onboardingSubtitle,
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 8,
                                ),
                                itemCount: _sessions.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final s = _sessions[index];
                                  final isOpen = s['status_sesi'] == 'buka';
                                  final details =
                                      List<dynamic>.from(s['details'] ?? []);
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
                                              child: Text(
                                                s['judul_sesi']?.toString() ??
                                                    'Sesi Absensi',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors
                                                          .onboardingTitle,
                                                    ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  _toggleStatusSesi(
                                                    s['id'] as int,
                                                  ),
                                              child: Text(
                                                isOpen ? 'Tutup Sesi' : 'Dibuka Lagi',
                                                style: TextStyle(
                                                  color: isOpen
                                                      ? AppColors.statusRed
                                                      : AppColors.statusGreen,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          'Tanggal: ${s['tanggal']} • Hadir: ${s['jumlah_hadir'] ?? 0} • Izin/Sakit: ${s['jumlah_izin'] ?? 0}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: AppColors.onboardingSubtitle,
                                          ),
                                        ),
                                        if (details.isNotEmpty) ...[
                                          const Divider(height: 18),
                                          ...details.map((d) {
                                            final mhs =
                                                d['mahasiswa']
                                                    as Map<String, dynamic>?;
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 4,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    mhs?['name']?.toString() ??
                                                        'Mahasiswa',
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                    ),
                                                  ),
                                                  Text(
                                                    d['status']
                                                            ?.toString()
                                                            .toUpperCase() ??
                                                        'HADIR',
                                                    style: const TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          AppColors.statusGreen,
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
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _bukaSesiBaru,
                      icon: const Icon(Icons.qr_code_2_rounded),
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
                          borderRadius: BorderRadius.circular(12),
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
}
