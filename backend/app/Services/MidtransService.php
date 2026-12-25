<?php

namespace App\Services;

use App\Models\Tagihan;
use App\Models\User;
use Illuminate\Support\Facades\Http;

class MidtransService
{
    public function isConfigured(): bool
    {
        return !empty(config('services.midtrans.server_key'));
    }

    public function isProduction(): bool
    {
        return (bool) config('services.midtrans.is_production', false);
    }

    public function snapBaseUrl(): string
    {
        return $this->isProduction()
            ? 'https://app.midtrans.com/snap/v1/transactions'
            : 'https://app.sandbox.midtrans.com/snap/v1/transactions';
    }

    public function apiBaseUrl(): string
    {
        return $this->isProduction()
            ? 'https://api.midtrans.com/v2'
            : 'https://api.sandbox.midtrans.com/v2';
    }

    public function createSnapTransaction(string $orderId, Tagihan $tagihan, User $user): array
    {
        if (!$this->isConfigured()) {
            $demoToken = 'DEMO-SNAP-' . $orderId;
            return [
                'mode' => 'sandbox_simulasi',
                'snap_token' => $demoToken,
                'redirect_url' => url("/midtrans/demo/{$orderId}"),
                'raw' => [
                    'token' => $demoToken,
                    'redirect_url' => url("/midtrans/demo/{$orderId}"),
                    'note' => 'MIDTRANS_SERVER_KEY belum diisi di .env; menggunakan halaman simulasi sandbox lokal.',
                ],
            ];
        }

        $serverKey = config('services.midtrans.server_key');
        $payload = [
            'transaction_details' => [
                'order_id' => $orderId,
                'gross_amount' => (int) $tagihan->nominal,
            ],
            'item_details' => [
                [
                    'id' => $tagihan->kode_tagihan,
                    'price' => (int) $tagihan->nominal,
                    'quantity' => 1,
                    'name' => substr($tagihan->judul, 0, 50),
                ],
            ],
            'customer_details' => [
                'first_name' => $user->name,
                'email' => $user->email,
            ],
        ];

        $response = Http::withBasicAuth($serverKey, '')
            ->acceptJson()
            ->timeout(15)
            ->post($this->snapBaseUrl(), $payload);

        if (!$response->successful()) {
            throw new \RuntimeException('Midtrans Snap error: ' . $response->body());
        }

        $json = $response->json();

        return [
            'mode' => $this->isProduction() ? 'production' : 'sandbox',
            'snap_token' => $json['token'] ?? null,
            'redirect_url' => $json['redirect_url'] ?? null,
            'raw' => $json,
        ];
    }

    public function checkTransactionStatus(string $orderId): ?array
    {
        if (!$this->isConfigured()) {
            return null;
        }

        $serverKey = config('services.midtrans.server_key');
        $response = Http::withBasicAuth($serverKey, '')
            ->acceptJson()
            ->timeout(15)
            ->get($this->apiBaseUrl() . "/{$orderId}/status");

        return $response->successful() ? $response->json() : null;
    }

    public function verifyWebhookSignature(string $orderId, string $statusCode, string $grossAmount, string $signatureKey): bool
    {
        $keys = array_filter([
            config('services.midtrans.signature_key'),
            config('services.midtrans.server_key'),
        ]);

        foreach ($keys as $key) {
            $expected = hash('sha512', $orderId . $statusCode . $grossAmount . $key);
            if (hash_equals($expected, $signatureKey)) {
                return true;
            }
        }

        return false;
    }
}
