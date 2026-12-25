<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Pembayaran;
use App\Models\Tagihan;
use App\Services\FcmService;
use App\Services\MidtransService;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class PembayaranController extends Controller
{
    public function tagihan(Request $request)
    {
        $user = $request->user();

        $tagihans = Tagihan::with(['pembayarans' => fn ($q) => $q->latest()])
            ->where('mahasiswa_id', $user->id)
            ->orderByRaw("FIELD(status, 'belum_bayar', 'menunggu', 'lunas')")
            ->orderBy('jatuh_tempo')
            ->get();

        return response()->json([
            'message' => 'Daftar tagihan mahasiswa',
            'midtrans_configured' => app(MidtransService::class)->isConfigured(),
            'data' => $tagihans,
        ]);
    }

    public function checkout(Request $request, MidtransService $midtrans)
    {
        $validated = $request->validate([
            'tagihan_id' => 'required|exists:tagihans,id',
        ]);

        $user = $request->user();
        $tagihan = Tagihan::where('id', $validated['tagihan_id'])
            ->where('mahasiswa_id', $user->id)
            ->firstOrFail();

        if ($tagihan->status === 'lunas') {
            return response()->json(['message' => 'Tagihan ini sudah lunas'], 422);
        }

        $orderId = 'EDN-' . $tagihan->id . '-' . strtoupper(Str::random(6));
        $snap = $midtrans->createSnapTransaction($orderId, $tagihan, $user);

        $pembayaran = Pembayaran::create([
            'tagihan_id' => $tagihan->id,
            'mahasiswa_id' => $user->id,
            'order_id' => $orderId,
            'gross_amount' => $tagihan->nominal,
            'snap_token' => $snap['snap_token'],
            'redirect_url' => $snap['redirect_url'],
            'transaction_status' => 'pending',
            'midtrans_response' => $snap['raw'],
        ]);

        $tagihan->update(['status' => 'menunggu']);

        return response()->json([
            'message' => 'Transaksi Midtrans berhasil dibuat',
            'mode' => $snap['mode'],
            'client_key' => config('services.midtrans.client_key'),
            'data' => $pembayaran->load('tagihan'),
        ], 201);
    }

    public function cekStatus(Request $request, string $orderId, MidtransService $midtrans, FcmService $fcm)
    {
        $pembayaran = Pembayaran::with(['tagihan', 'mahasiswa'])
            ->where('order_id', $orderId)
            ->where('mahasiswa_id', $request->user()->id)
            ->firstOrFail();

        if ($midtrans->isConfigured()) {
            $statusResp = $midtrans->checkTransactionStatus($orderId);
            if ($statusResp) {
                $this->applyMidtransStatus($pembayaran, $statusResp, $fcm);
            }
        } elseif ($request->boolean('simulate_paid', false)) {
            $this->applyMidtransStatus($pembayaran, [
                'transaction_status' => 'settlement',
                'payment_type' => $request->input('payment_type', 'qris_sandbox'),
                'status_message' => 'Simulated Sandbox Payment Success',
            ], $fcm);
        }

        return response()->json([
            'message' => 'Status transaksi diperbarui',
            'data' => $pembayaran->fresh('tagihan'),
        ]);
    }

    public function webhook(Request $request, MidtransService $midtrans, FcmService $fcm)
    {
        $orderId = (string) $request->input('order_id', '');
        $statusCode = (string) $request->input('status_code', '');
        $grossAmount = (string) $request->input('gross_amount', '');
        $signatureKey = (string) $request->input('signature_key', '');

        if ($midtrans->isConfigured() && !$midtrans->verifyWebhookSignature($orderId, $statusCode, $grossAmount, $signatureKey)) {
            return response()->json(['message' => 'Invalid Midtrans signature'], 403);
        }

        $pembayaran = Pembayaran::with(['tagihan', 'mahasiswa'])->where('order_id', $orderId)->first();
        if (!$pembayaran) {
            return response()->json(['message' => 'Order tidak ditemukan'], 404);
        }

        $this->applyMidtransStatus($pembayaran, $request->all(), $fcm);

        return response()->json(['message' => 'Webhook processed']);
    }

    public function applyMidtransStatus(Pembayaran $pembayaran, array $payload, FcmService $fcm): void
    {
        $trxStatus = $payload['transaction_status'] ?? 'pending';
        $fraudStatus = $payload['fraud_status'] ?? 'accept';
        $paymentType = $payload['payment_type'] ?? $pembayaran->payment_type;

        $isPaid = ($trxStatus === 'settlement') || ($trxStatus === 'capture' && $fraudStatus === 'accept');
        $isFailed = in_array($trxStatus, ['cancel', 'deny', 'expire'], true);

        $pembayaran->update([
            'transaction_status' => $trxStatus,
            'payment_type' => $paymentType,
            'midtrans_response' => $payload,
            'paid_at' => $isPaid ? ($pembayaran->paid_at ?? now()) : $pembayaran->paid_at,
        ]);

        if ($isPaid && $pembayaran->tagihan && $pembayaran->tagihan->status !== 'lunas') {
            $pembayaran->tagihan->update(['status' => 'lunas']);

            if ($pembayaran->mahasiswa) {
                $fcm->sendToUser(
                    $pembayaran->mahasiswa,
                    'Pembayaran Lunas (Midtrans)',
                    $pembayaran->tagihan->judul . ' sebesar Rp ' . number_format($pembayaran->gross_amount, 0, ',', '.') . ' berhasil dibayar.',
                    'pembayaran',
                    (string) $pembayaran->id
                );
            }
        } elseif ($isFailed && $pembayaran->tagihan && $pembayaran->tagihan->status !== 'lunas') {
            $pembayaran->tagihan->update(['status' => 'belum_bayar']);
        }
    }
}
