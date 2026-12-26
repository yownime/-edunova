<?php

namespace App\Services;

use App\Models\Notifikasi;
use App\Models\User;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class FcmService
{
    public function sendToUser(User $user, string $judul, string $pesan, string $tipe = 'umum', ?string $dataId = null): Notifikasi
    {
        $sent = false;
        if (!empty($user->fcm_token)) {
            $sent = $this->dispatchFcmMessage($user->fcm_token, $judul, $pesan, [
                'tipe' => $tipe,
                'data_id' => (string) ($dataId ?? ''),
            ]);
        }

        return Notifikasi::create([
            'user_id' => $user->id,
            'target_role' => $user->role,
            'judul' => $judul,
            'pesan' => $pesan,
            'tipe' => $tipe,
            'data_id' => $dataId,
            'is_read' => false,
            'fcm_sent' => $sent,
        ]);
    }

    public function sendToUsers(iterable $users, string $judul, string $pesan, string $tipe = 'umum', ?string $dataId = null): int
    {
        $sent = 0;
        foreach ($users as $user) {
            $notif = $this->sendToUser($user, $judul, $pesan, $tipe, $dataId);
            if ($notif->fcm_sent) {
                $sent++;
            }
        }
        return $sent;
    }

    public function broadcastByRole(string $targetRole, string $judul, string $pesan, string $tipe = 'umum', ?string $dataId = null): array
    {
        $query = User::query()->whereNotNull('fcm_token')->where('fcm_token', '!=', '');
        if ($targetRole !== 'semua') {
            $query->where('role', $targetRole);
        }

        $tokens = $query->pluck('fcm_token')->unique()->values();
        $sentCount = 0;

        foreach ($tokens as $token) {
            if ($this->dispatchFcmMessage($token, $judul, $pesan, [
                'tipe' => $tipe,
                'data_id' => (string) ($dataId ?? ''),
            ])) {
                $sentCount++;
            }
        }

        $notifikasi = Notifikasi::create([
            'user_id' => null,
            'target_role' => $targetRole,
            'judul' => $judul,
            'pesan' => $pesan,
            'tipe' => $tipe,
            'data_id' => $dataId,
            'is_read' => false,
            'fcm_sent' => $sentCount > 0,
        ]);

        return [
            'notifikasi' => $notifikasi,
            'target_tokens' => $tokens->count(),
            'sent_count' => $sentCount,
            'configured' => $this->isConfigured(),
        ];
    }

    public function isConfigured(): bool
    {
        return $this->loadCredentials() !== null;
    }

    private function loadCredentials(): ?array
    {
        $b64 = config('services.firebase.credentials_b64');
        if (!empty($b64)) {
            $decodedB64 = base64_decode((string) $b64, true);
            if ($decodedB64 !== false) {
                $decoded = json_decode($decodedB64, true);
                if (is_array($decoded) && !empty($decoded['private_key'])) {
                    return $decoded;
                }
            }
        }

        $rawJson = config('services.firebase.credentials_json');
        if (!empty($rawJson)) {
            $decoded = json_decode((string) $rawJson, true);
            if (is_array($decoded) && !empty($decoded['private_key'])) {
                return $decoded;
            }
        }

        $path = $this->resolveCredentialsPath();
        if ($path !== null && file_exists($path)) {
            $decoded = json_decode(file_get_contents($path), true);
            if (is_array($decoded) && !empty($decoded['private_key'])) {
                return $decoded;
            }
        }

        return null;
    }

    private function resolveCredentialsPath(): ?string
    {
        $configured = config('services.firebase.credentials');
        if (empty($configured)) {
            return null;
        }
        if (file_exists($configured)) {
            return $configured;
        }
        $basePath = base_path($configured);
        return file_exists($basePath) ? $basePath : null;
    }

    private function dispatchFcmMessage(string $token, string $title, string $body, array $data = []): bool
    {
        $credentials = $this->loadCredentials();
        if (!$credentials) {
            return false;
        }

        try {
            $projectId = $credentials['project_id'] ?? config('services.firebase.project_id');
            $accessToken = $this->fetchAccessToken($credentials);

            if (!$accessToken || !$projectId) {
                return false;
            }

            $response = Http::withToken($accessToken)
                ->timeout(10)
                ->post("https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send", [
                    'message' => [
                        'token' => $token,
                        'notification' => [
                            'title' => $title,
                            'body' => $body,
                        ],
                        'data' => array_map('strval', $data),
                        'android' => [
                            'priority' => 'high',
                            'notification' => [
                                'channel_id' => 'edunova_channel',
                            ],
                        ],
                    ],
                ]);

            return $response->successful();
        } catch (\Throwable $e) {
            Log::warning('FCM send failed: ' . $e->getMessage());
            return false;
        }
    }

    private function fetchAccessToken(array $credentials): ?string
    {
        if (empty($credentials['client_email']) || empty($credentials['private_key'])) {
            return null;
        }

        $now = time();
        $header = $this->base64UrlEncode(json_encode(['alg' => 'RS256', 'typ' => 'JWT']));
        $claim = $this->base64UrlEncode(json_encode([
            'iss' => $credentials['client_email'],
            'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
            'aud' => 'https://oauth2.googleapis.com/token',
            'iat' => $now,
            'exp' => $now + 3600,
        ]));

        $unsigned = $header . '.' . $claim;
        $signature = '';
        if (!openssl_sign($unsigned, $signature, $credentials['private_key'], OPENSSL_ALGO_SHA256)) {
            return null;
        }

        $jwt = $unsigned . '.' . $this->base64UrlEncode($signature);

        $response = Http::asForm()
            ->timeout(10)
            ->post('https://oauth2.googleapis.com/token', [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => $jwt,
            ]);

        return $response->successful() ? $response->json('access_token') : null;
    }

    private function base64UrlEncode(string $data): string
    {
        return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
    }
}
