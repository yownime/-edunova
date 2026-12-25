<?php

namespace App\Providers;

use App\Models\User;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        if (
            $this->app->runningInConsole() ||
            $this->app->runningUnitTests() ||
            !filter_var(env('AUTO_MIGRATE', true), FILTER_VALIDATE_BOOLEAN)
        ) {
            return;
        }

        if (request()->is('setup/migrate')) {
            return;
        }

        try {
            $files = glob(database_path('migrations/*.php')) ?: [];
            sort($files);
            $hash = md5(implode('|', array_map('basename', $files)));
            $markerPath = storage_path('framework/auto_migrate.hash');

            if (is_file($markerPath) && trim((string) @file_get_contents($markerPath)) === $hash) {
                return;
            }

            Artisan::call('migrate', ['--force' => true]);

            if (Schema::hasTable('users') && User::count() === 0) {
                Artisan::call('db:seed', ['--force' => true]);
            }

            @file_put_contents($markerPath, $hash);
        } catch (\Throwable $e) {
            Log::warning('Auto-migrate skipped: ' . $e->getMessage());
        }
    }
}
