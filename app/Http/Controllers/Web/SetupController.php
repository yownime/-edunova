<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Artisan;

class SetupController extends Controller
{
    public function migrate(Request $request)
    {
        $expectedKey = (string) config('services.deploy.setup_key', '');
        $providedKey = (string) ($request->query('key') ?? $request->header('X-Setup-Key') ?? '');

        if ($expectedKey === '' || !hash_equals($expectedKey, $providedKey)) {
            return response()->json([
                'status' => 'forbidden',
                'message' => 'DEPLOY_SETUP_KEY tidak valid atau belum diatur di .env.',
            ], 403);
        }

        $logs = [];

        Artisan::call('migrate', ['--force' => true]);
        $logs['migrate'] = trim(Artisan::output());

        if ($request->boolean('seed', true)) {
            Artisan::call('db:seed', ['--force' => true]);
            $logs['seed'] = trim(Artisan::output());
        }

        try {
            if (!file_exists(public_path('storage'))) {
                Artisan::call('storage:link');
                $logs['storage_link'] = trim(Artisan::output());
            }
        } catch (\Throwable $e) {
            $logs['storage_link'] = 'Skipped (fallback /storage route active): ' . $e->getMessage();
        }

        Artisan::call('optimize:clear');
        $logs['optimize_clear'] = trim(Artisan::output());

        return response()->json([
            'status' => 'ok',
            'message' => 'Database migrate & seed berhasil dijalankan.',
            'logs' => $logs,
        ]);
    }

    public function serveStorage(string $path)
    {
        $baseDir = realpath(storage_path('app/public'));
        if (!$baseDir) {
            abort(404);
        }

        $target = realpath($baseDir . DIRECTORY_SEPARATOR . ltrim($path, '/\\'));
        if (!$target || !str_starts_with($target, $baseDir) || !is_file($target)) {
            abort(404);
        }

        return response()->file($target);
    }
}
