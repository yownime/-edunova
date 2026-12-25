<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Api\PembayaranController;
use App\Http\Controllers\Controller;
use App\Models\Pembayaran;
use App\Services\FcmService;
use Illuminate\Http\Request;

class MidtransWebController extends Controller
{
    public function showDemoCheckout(string $orderId)
    {
        $pembayaran = Pembayaran::with(['tagihan', 'mahasiswa'])
            ->where('order_id', $orderId)
            ->firstOrFail();

        return view('midtrans.demo', compact('pembayaran'));
    }

    public function completeDemoCheckout(Request $request, string $orderId, FcmService $fcm)
    {
        $pembayaran = Pembayaran::with(['tagihan', 'mahasiswa'])
            ->where('order_id', $orderId)
            ->firstOrFail();

        $action = $request->input('action', 'pay');
        $paymentType = $request->input('payment_type', 'qris');

        $apiCtrl = app(PembayaranController::class);

        if ($action === 'cancel') {
            $apiCtrl->applyMidtransStatus($pembayaran, [
                'transaction_status' => 'cancel',
                'payment_type' => $paymentType,
                'status_message' => 'Cancelled in Sandbox Demo',
            ], $fcm);

            return redirect()->route('midtrans.demo', $orderId)
                ->with('info', 'Transaksi dibatalkan.');
        }

        $apiCtrl->applyMidtransStatus($pembayaran, [
            'transaction_status' => 'settlement',
            'payment_type' => $paymentType,
            'status_message' => 'Paid via Midtrans Sandbox Demo',
        ], $fcm);

        return redirect()->route('midtrans.demo', $orderId)
            ->with('success', 'Pembayaran berhasil! Silakan kembali ke aplikasi.');
    }
}
