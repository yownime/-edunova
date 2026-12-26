import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  void _showFaqSheet(BuildContext context) {
    const faqs = [
      (
        'Bagaimana cara bergabung ke kelas dosen?',
        'Buka Beranda > Gabung Kelas atau Profil > Gabung & Ambil Kelas. Masukkan Kode Gabung dari dosen (misal: SI501A) atau tekan Ambil pada katalog kelas tersedia.'
      ),
      (
        'Kenapa jadwal dan tugas saya masih kosong?',
        'Akun mahasiswa baru tidak otomatis tergabung ke kelas demo. Setelah Anda bergabung ke mata kuliah, jadwal, materi, tugas, absensi, dan nilai akan otomatis muncul.'
      ),
      (
        'Bagaimana cara membayar UKT via Midtrans?',
        'Buka menu Bayar UKT di Beranda atau Profil, pilih tagihan belum lunas, lalu pilih Bayar Sekarang. Status lunas otomatis diperbarui setelah pembayaran selesai.'
      ),
      (
        'Materi atau file tugas tidak mau terbuka?',
        'Pastikan koneksi internet aktif dan aplikasi pembuka PDF/browser terpasang di perangkat Android Anda. Jika masih bermasalah, laporkan ke Admin melalui menu di bawah.'
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.45,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Pertanyaan Umum (FAQ)',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.onboardingTitle,
              ),
            ),
            const SizedBox(height: 16),
            ...faqs.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: AppColors.onboardingBgTop,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ExpansionTile(
                  shape: const Border(),
                  title: Text(
                    item.$1,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onboardingTitle,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Text(
                        item.$2,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColors.onboardingSubtitle,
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
    );
  }

  void _showGuideSheet(BuildContext context) {
    const steps = [
      (
        '1. Gabung Kelas Mata Kuliah',
        'Masuk ke Beranda > Gabung Kelas, lalu masukkan Kode Gabung dari dosen atau pilih mata kuliah dari katalog.'
      ),
      (
        '2. Akses Jadwal & Materi Kuliah',
        'Setelah bergabung, cek tab Jadwal untuk jadwal harian dan menu Materi Kuliah untuk membaca atau mengunduh modul dari dosen.'
      ),
      (
        '3. Kumpulkan Tugas & Cek Nilai',
        'Masuk ke tab Tugas, unggah file jawaban PDF/DOCX Anda sebelum deadline, lalu pantau nilai serta feedback di menu Nilai.'
      ),
      (
        '4. Pembayaran UKT Otomatis',
        'Gunakan menu Bayar UKT di Beranda untuk checkout via Midtrans (QRIS, Virtual Account, GoPay, atau metode lainnya).'
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.68,
        maxChildSize: 0.9,
        minChildSize: 0.45,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Panduan Penggunaan Mahasiswa',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.onboardingTitle,
              ),
            ),
            const SizedBox(height: 16),
            ...steps.map(
              (s) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.onboardingBgTop,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.$1,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.buttonPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.$2,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.onboardingSubtitle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReportAdminSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _ReportAdminSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.onboardingBgTop,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.onboardingGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.onboardingTitle,
                        size: 24,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      'Bantuan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                _buildHelpCard(
                  icon: Icons.help_rounded,
                  title: 'Pertanyaan Umum (FAQ)',
                  subtitle: 'Lihat jawaban pertanyaan yang sering diajukan',
                  onTap: () => _showFaqSheet(context),
                ),
                const SizedBox(height: 12),
                _buildHelpCard(
                  icon: Icons.menu_book_rounded,
                  title: 'Panduan Penggunaan',
                  subtitle: 'Cara gabung kelas, kumpul tugas, dan bayar UKT',
                  onTap: () => _showGuideSheet(context),
                ),
                const SizedBox(height: 12),
                _buildHelpCard(
                  icon: Icons.support_agent_rounded,
                  title: 'Hubungi Admin & Laporkan Masalah',
                  subtitle: 'Kirim pesan atau laporkan kendala ke Admin Web',
                  onTap: () => _showReportAdminSheet(context),
                ),
                const SizedBox(height: 48),
                Center(
                  child: Text(
                    'Edunova Mahasiswa • Versi 1.0.0',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onboardingSubtitle,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHelpCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 14.0),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.buttonPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onboardingTitle,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w400,
                      color: AppColors.onboardingSubtitle,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.onboardingSubtitle,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportAdminSheet extends StatefulWidget {
  const _ReportAdminSheet();

  @override
  State<_ReportAdminSheet> createState() => _ReportAdminSheetState();
}

class _ReportAdminSheetState extends State<_ReportAdminSheet> {
  final _judulCtrl = TextEditingController();
  final _pesanCtrl = TextEditingController();
  String _kategori = 'kendala';
  bool _sending = false;
  bool _loadingHistory = true;
  List<dynamic> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _pesanCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _loadingHistory = true);
    try {
      final res = await ApiService.instance.get('/laporan');
      if (!mounted) return;
      setState(() => _history = List<dynamic>.from(res['data'] ?? []));
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  Future<void> _send() async {
    if (_judulCtrl.text.trim().isEmpty || _pesanCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi subjek dan pesan laporan')),
      );
      return;
    }

    setState(() => _sending = true);
    try {
      await ApiService.instance.post('/laporan', {
        'judul': _judulCtrl.text.trim(),
        'kategori': _kategori,
        'pesan': _pesanCtrl.text.trim(),
      });
      if (!mounted) return;
      _judulCtrl.clear();
      _pesanCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesan terkirim ke Admin Web!'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
      await _loadHistory();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim laporan: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Hubungi Admin & Lapor Masalah',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.onboardingTitle,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pesan Anda langsung masuk ke menu Laporan & Bantuan di Web Admin.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: AppColors.onboardingSubtitle,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'kendala', child: Text('Kendala / Bug')),
                DropdownMenuItem(value: 'akun', child: Text('Bantuan Akun')),
                DropdownMenuItem(value: 'pembayaran', child: Text('Tagihan & UKT')),
                DropdownMenuItem(value: 'lainnya', child: Text('Saran / Lainnya')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _kategori = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                labelText: 'Subjek / Judul Pesan',
                hintText: 'Contoh: Tidak bisa mengunduh materi pertemuan 3',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pesanCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Detail Pesan atau Masalah',
                hintText: 'Jelaskan kendala atau pertanyaan Anda untuk Admin...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _sending ? null : _send,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  _sending ? 'Mengirim...' : 'Kirim ke Admin',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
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
            const SizedBox(height: 24),
            Text(
              'Riwayat Pesan Anda',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: AppColors.onboardingTitle,
              ),
            ),
            const SizedBox(height: 10),
            if (_loadingHistory)
              const Center(child: CircularProgressIndicator())
            else if (_history.isEmpty)
              Text(
                'Belum ada laporan yang dikirim.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: AppColors.onboardingSubtitle,
                ),
              )
            else
              ..._history.map((item) {
                final status = item['status']?.toString() ?? 'baru';
                final balasan = item['balasan_admin']?.toString();
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.onboardingBgTop,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item['judul']?.toString() ?? '-',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: status == 'selesai'
                                  ? AppColors.statusGreen.withValues(alpha: 0.14)
                                  : AppColors.buttonPrimary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: status == 'selesai'
                                    ? AppColors.statusGreen
                                    : AppColors.buttonPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item['pesan']?.toString() ?? '-',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: AppColors.onboardingSubtitle,
                        ),
                      ),
                      if (balasan != null && balasan.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Balasan Admin: $balasan',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.buttonPrimary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
