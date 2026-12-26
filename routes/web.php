<?php

use App\Http\Controllers\Web\AdminController;
use App\Http\Controllers\Web\FileController;
use App\Http\Controllers\Web\MidtransWebController;
use App\Http\Controllers\Web\SetupController;
use App\Models\MataKuliah;
use App\Models\Materi;
use App\Models\Pengumuman;
use App\Models\Tugas;
use App\Models\User;
use App\Services\FcmService;
use App\Services\MidtransService;
use Illuminate\Support\Facades\Route;

Route::get('/', function (FcmService $fcm, MidtransService $midtrans) {
    $stats = [
        'dosen' => 0,
        'mahasiswa' => 0,
        'matkul' => 0,
        'materi' => 0,
        'tugas' => 0,
    ];
    $mataKuliahs = collect();
    $pengumumans = collect();

    try {
        $stats = [
            'dosen' => User::where('role', 'dosen')->count(),
            'mahasiswa' => User::where('role', 'mahasiswa')->count(),
            'matkul' => MataKuliah::count(),
            'materi' => Materi::count(),
            'tugas' => Tugas::count(),
        ];
        $mataKuliahs = MataKuliah::with('dosen:id,name')->orderBy('hari')->orderBy('jam')->get();
        $pengumumans = Pengumuman::with('user:id,name')->latest()->limit(3)->get();
    } catch (\Throwable) {
        // Fallback aman jika database belum dimigrasi
    }

    return view('welcome', [
        'stats' => $stats,
        'mataKuliahs' => $mataKuliahs,
        'pengumumans' => $pengumumans,
        'fcmReady' => $fcm->isConfigured(),
        'midtransReady' => $midtrans->isConfigured(),
    ]);
})->name('landing');

// Trigger migrasi & seeder aman via browser (tanpa perlu terminal/SSH di hosting Wasmer)
Route::get('/setup/migrate', [SetupController::class, 'migrate'])->name('setup.migrate');
// Fallback serving file storage apabila symlink public/storage tidak tersedia di hosting
Route::get('/storage/{path}', [SetupController::class, 'serveStorage'])->where('path', '.*');
// Serving file upload persisten dari database MySQL
Route::get('/files/{id}/{name?}', [FileController::class, 'serve'])->name('files.serve');
// Halaman baca & cetak materi kuliah bawaan server
Route::get('/materi/{id}/baca', [FileController::class, 'bacaMateri'])->name('materi.baca');

Route::get('/midtrans/demo/{orderId}', [MidtransWebController::class, 'showDemoCheckout'])->name('midtrans.demo');
Route::post('/midtrans/demo/{orderId}', [MidtransWebController::class, 'completeDemoCheckout'])->name('midtrans.demo.complete');

Route::prefix('admin')->name('admin.')->group(function () {
    Route::get('/login', [AdminController::class, 'showLogin'])->name('login');
    Route::post('/login', [AdminController::class, 'login'])->name('login.post');
    Route::post('/logout', [AdminController::class, 'logout'])->name('logout');

    Route::middleware(\App\Http\Middleware\EnsureAdmin::class)->group(function () {
        Route::get('/', [AdminController::class, 'dashboard'])->name('dashboard');
        Route::get('/users', [AdminController::class, 'users'])->name('users');
        Route::post('/users', [AdminController::class, 'storeUser'])->name('users.store');
        Route::delete('/users/{id}', [AdminController::class, 'deleteUser'])->name('users.delete');

        Route::get('/akademik', [AdminController::class, 'akademik'])->name('akademik');
        Route::post('/mata-kuliah', [AdminController::class, 'storeMataKuliah'])->name('matkul.store');
        Route::post('/mata-kuliah/{id}/dosen', [AdminController::class, 'assignDosen'])->name('matkul.assign');
        Route::delete('/mata-kuliah/{id}', [AdminController::class, 'deleteMataKuliah'])->name('matkul.delete');
        Route::post('/tugas', [AdminController::class, 'storeTugas'])->name('tugas.store');
        Route::post('/pengumpulan/{id}/nilai', [AdminController::class, 'beriNilai'])->name('nilai.store');
        Route::post('/pengumuman', [AdminController::class, 'storePengumuman'])->name('pengumuman.store');

        Route::get('/pembayaran', [AdminController::class, 'pembayaran'])->name('pembayaran');
        Route::post('/tagihan', [AdminController::class, 'storeTagihan'])->name('tagihan.store');
        Route::post('/pembayaran/{id}/konfirmasi', [AdminController::class, 'konfirmasiPembayaran'])->name('pembayaran.konfirmasi');

        Route::get('/notifikasi', [AdminController::class, 'notifikasi'])->name('notifikasi');
        Route::post('/notifikasi', [AdminController::class, 'sendBroadcast'])->name('notifikasi.send');
        Route::get('/reports', [AdminController::class, 'reports'])->name('reports');
        Route::post('/reports/{id}/reply', [AdminController::class, 'replyReport'])->name('reports.reply');
        Route::post('/system/migrate', [AdminController::class, 'runMigrate'])->name('system.migrate');
    });
});
