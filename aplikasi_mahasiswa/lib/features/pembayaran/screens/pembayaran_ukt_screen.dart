import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/services/api_service.dart';
import '../../../core/theme/app_colors.dart';

class PembayaranUktScreen extends StatefulWidget {
  const PembayaranUktScreen({super.key});

  @override
  State<PembayaranUktScreen> createState() => _PembayaranUktScreenState();
}

class _PembayaranUktScreenState extends State<PembayaranUktScreen>
    with WidgetsBindingObserver {
  bool _loading = true;
  bool _midtransConfigured = false;
  List<dynamic> _tagihans = [];
  String? _activeOrderId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTagihan();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _activeOrderId != null) {
      _cekStatus(_activeOrderId!);
    }
  }

  Future<void> _loadTagihan() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.instance.get('/pembayaran/tagihan');
      if (!mounted) return;
      setState(() {
        _midtransConfigured = res['midtrans_configured'] == true;
        _tagihans = List<dynamic>.from(res['data'] ?? []);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memuat tagihan: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _formatRupiah(dynamic amount) {
    final val = int.tryParse(amount.toString()) ?? 0;
    final str = val.toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      buf.write(str[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buf.write('.');
      }
    }
    return 'Rp $buf';
  }

  Future<void> _bayarMidtrans(Map<String, dynamic> tagihan) async {
    try {
      final res = await ApiService.instance.post('/pembayaran/checkout', {
        'tagihan_id': tagihan['id'],
      });

      final data = Map<String, dynamic>.from(res['data'] as Map);
      final orderId = data['order_id']?.toString() ?? '';
      final redirectUrl = data['redirect_url']?.toString() ?? '';
      final mode = res['mode']?.toString() ?? 'sandbox';

      if (!mounted) return;
      setState(() {
        _activeOrderId = orderId;
      });

      if (redirectUrl.isNotEmpty) {
        final uri = Uri.parse(redirectUrl);
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }

      if (!mounted) return;
      _showPaymentSheet(orderId, mode);
      _loadTagihan();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Checkout gagal: $e')));
      }
    }
  }

  void _showPaymentSheet(String orderId, String mode) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Menunggu Pembayaran Midtrans',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.onboardingTitle,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Order ID: $orderId\nSetelah menyelesaikan pembayaran di halaman Midtrans, tekan tombol Cek Status di bawah.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.onboardingSubtitle,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _cekStatus(orderId);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.buttonPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Cek Status Pembayaran'),
              ),
            ),
            if (!_midtransConfigured || mode == 'sandbox_simulasi') ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _cekStatus(orderId, simulatePaid: true);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.statusGreen,
                    side: const BorderSide(color: AppColors.statusGreen),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Simulasi Bayar Sukses (Sandbox)'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _cekStatus(String orderId, {bool simulatePaid = false}) async {
    try {
      final res = await ApiService.instance.post(
        '/pembayaran/$orderId/cek-status',
        {'simulate_paid': simulatePaid},
      );
      final data = res['data'] as Map<String, dynamic>?;
      final status = data?['transaction_status']?.toString() ?? 'pending';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status transaksi $orderId: ${status.toUpperCase()}'),
          backgroundColor: status == 'settlement' || status == 'capture'
              ? AppColors.statusGreen
              : AppColors.buttonPrimary,
        ),
      );
      if (status == 'settlement' || status == 'capture') {
        _activeOrderId = null;
      }
      _loadTagihan();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal cek status: $e')));
      }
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
                      'Pembayaran UKT & Tagihan',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onboardingTitle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.buttonPrimary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Midtrans Payment Gateway',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _midtransConfigured
                            ? 'Mode Midtrans Sandbox API Aktif (QRIS, VA Bank, E-Wallet)'
                            : 'Mode Simulasi Sandbox Lokal aktif (otomatis terhubung ke Web Admin)',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        onRefresh: _loadTagihan,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                          itemCount: _tagihans.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final t = Map<String, dynamic>.from(
                              _tagihans[index] as Map,
                            );
                            final status = t['status']?.toString() ?? 'belum_bayar';
                            final isPaid = status == 'lunas';
                            final payments =
                                List<dynamic>.from(t['pembayarans'] ?? []);
                            final latestPay = payments.isNotEmpty
                                ? Map<String, dynamic>.from(
                                    payments.first as Map,
                                  )
                                : null;

                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.cardBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          t['judul']?.toString() ?? '-',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14.5,
                                            color: AppColors.onboardingTitle,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isPaid
                                              ? AppColors.statusGreen
                                                    .withValues(alpha: 0.14)
                                              : AppColors.statusRed.withValues(
                                                  alpha: 0.12,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          status
                                              .replaceAll('_', ' ')
                                              .toUpperCase(),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: isPaid
                                                ? AppColors.statusGreen
                                                : AppColors.statusRed,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatRupiah(t['nominal']),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.buttonPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Kode: ${t['kode_tagihan']} • Jatuh tempo: ${t['jatuh_tempo']}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: AppColors.onboardingSubtitle,
                                    ),
                                  ),
                                  if (!isPaid) ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ElevatedButton.icon(
                                            onPressed: () => _bayarMidtrans(t),
                                            icon: const Icon(
                                              Icons.payment_rounded,
                                              size: 18,
                                            ),
                                            label: const Text('Bayar Midtrans'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.buttonPrimary,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (latestPay != null) ...[
                                          const SizedBox(width: 8),
                                          OutlinedButton(
                                            onPressed: () => _cekStatus(
                                              latestPay['order_id'].toString(),
                                              simulatePaid: !_midtransConfigured,
                                            ),
                                            child: const Text('Cek Status'),
                                          ),
                                        ],
                                      ],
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
