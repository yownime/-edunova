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
  final _kodeCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  bool _submitting = false;
  bool _changed = false;
  List<dynamic> _catalog = [];

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  void dispose() {
    _kodeCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.instance.get('/mata-kuliah/tersedia');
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

  Future<void> _joinByCode() async {
    final code = _kodeCtrl.text.trim().toUpperCase();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan Kode Gabung kelas dari dosen')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final res = await ApiService.instance.post('/mata-kuliah/join', {
        'kode_gabung': code,
      });
      if (!mounted) return;
      _kodeCtrl.clear();
      _changed = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res['message']?.toString() ?? 'Berhasil gabung kelas!'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      await _loadCatalog();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _joinById(int id, String name) async {
    setState(() => _submitting = true);
    try {
      await ApiService.instance.post('/mata-kuliah/join', {
        'mata_kuliah_id': id,
      });
      if (!mounted) return;
      _changed = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berhasil bergabung ke $name'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      await _loadCatalog();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal gabung kelas: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _leaveClass(int id, String name) async {
    setState(() => _submitting = true);
    try {
      await ApiService.instance.delete('/mata-kuliah/$id/leave');
      if (!mounted) return;
      _changed = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Anda keluar dari kelas $name')),
      );
      await _loadCatalog();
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
      final kodeGabung = (c['kode_gabung'] ?? '').toString().toLowerCase();
      final dosen = (c['dosen']?['name'] ?? '').toString().toLowerCase();
      return nama.contains(q) ||
          kode.contains(q) ||
          kodeGabung.contains(q) ||
          dosen.contains(q);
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
                        'Gabung & Ambil Kelas',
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

                // Input Kode Gabung
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Punya Kode Gabung dari Dosen?',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onboardingTitle,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _kodeCtrl,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  hintText: 'Contoh: SI501A',
                                  isDense: true,
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: _submitting ? null : _joinByCode,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.buttonPrimary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                'Gabung',
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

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
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Text(
                    'Katalog Kelas Tersedia (${filtered.length})',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onboardingTitle,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : RefreshIndicator(
                          onRefresh: _loadCatalog,
                          child: filtered.isEmpty
                              ? ListView(
                                  padding: const EdgeInsets.all(24),
                                  children: [
                                    Text(
                                      'Belum ada mata kuliah yang tersedia.',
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
                                    final kodeGabung =
                                        mk['kode_gabung']?.toString() ?? '-';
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
                                                  'Dosen: $dosen',
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        color: AppColors
                                                            .onboardingSubtitle,
                                                      ),
                                                ),
                                                Text(
                                                  '$jadwal • Kode: $kodeGabung',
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
                                                      : () =>
                                                          _joinById(id, nama),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .buttonPrimary,
                                                        foregroundColor:
                                                            Colors.white,
                                                      ),
                                                  child: const Text('Ambil'),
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
