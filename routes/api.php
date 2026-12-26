<?php

use App\Http\Controllers\Api\AbsensiController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\LaporanController;
use App\Http\Controllers\Api\MataKuliahController;
use App\Http\Controllers\Api\MateriController;
use App\Http\Controllers\Api\NotifikasiController;
use App\Http\Controllers\Api\PembayaranController;
use App\Http\Controllers\Api\PengumpulanController;
use App\Http\Controllers\Api\PengumumanController;
use App\Http\Controllers\Api\TugasController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

// Auth Email & Sinkronisasi Firebase (Email / Google)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/auth/firebase-sync', [AuthController::class, 'firebaseSync']);

// Webhook Midtrans (public endpoint dipanggil oleh Midtrans Server)
Route::post('/midtrans/webhook', [PembayaranController::class, 'webhook']);

Route::middleware('auth:sanctum')->group(function () {
    Route::get('/user', fn (Request $request) => $request->user());
    Route::put('/profile', [AuthController::class, 'updateProfile']);
    Route::post('/fcm-token', [AuthController::class, 'saveFcmToken']);
    Route::post('/logout', [AuthController::class, 'logout']);

    // Dashboard ringkasan
    Route::get('/dashboard/dosen', [DashboardController::class, 'dosen']);
    Route::get('/dashboard/mahasiswa', [DashboardController::class, 'mahasiswa']);

    // Mata Kuliah, Jadwal & Join Kelas
    Route::get('/mata-kuliah', [MataKuliahController::class, 'index']);
    Route::get('/mata-kuliah/tersedia', [MataKuliahController::class, 'tersedia']);
    Route::post('/mata-kuliah/join', [MataKuliahController::class, 'join']);
    Route::delete('/mata-kuliah/{id}/leave', [MataKuliahController::class, 'leave']);
    Route::get('/jadwal', [MataKuliahController::class, 'jadwal']);
    Route::post('/mata-kuliah', [MataKuliahController::class, 'store']);
    Route::put('/mata-kuliah/{id}', [MataKuliahController::class, 'update']);
    Route::delete('/mata-kuliah/{id}', [MataKuliahController::class, 'destroy']);

    // Materi
    Route::get('/materi', [MateriController::class, 'index']);
    Route::post('/materi', [MateriController::class, 'store']);
    Route::delete('/materi/{id}', [MateriController::class, 'destroy']);

    // Tugas
    Route::get('/tugas', [TugasController::class, 'index']);
    Route::post('/tugas', [TugasController::class, 'store']);
    Route::put('/tugas/{id}', [TugasController::class, 'update']);
    Route::delete('/tugas/{id}', [TugasController::class, 'destroy']);

    // Pengumpulan & Nilai
    Route::get('/pengumpulan', [PengumpulanController::class, 'index']);
    Route::post('/pengumpulan', [PengumpulanController::class, 'store']);
    Route::get('/pengumpulan/dosen', [PengumpulanController::class, 'dosenIndex']);
    Route::put('/pengumpulan/{id}/nilai', [PengumpulanController::class, 'beriNilai']);
    Route::get('/nilai/rekap', [PengumpulanController::class, 'rekapNilai']);

    // Absensi
    Route::get('/absensi', [AbsensiController::class, 'index']);
    Route::post('/absensi', [AbsensiController::class, 'store']);
    Route::post('/absensi/{id}/hadir', [AbsensiController::class, 'tandaiHadir']);
    Route::put('/absensi/{id}/tutup', [AbsensiController::class, 'tutup']);

    // Pengumuman
    Route::get('/pengumuman', [PengumumanController::class, 'index']);
    Route::post('/pengumuman', [PengumumanController::class, 'store']);
    Route::delete('/pengumuman/{id}', [PengumumanController::class, 'destroy']);

    // Notifikasi & FCM
    Route::get('/notifikasi', [NotifikasiController::class, 'index']);
    Route::post('/notifikasi/{id}/read', [NotifikasiController::class, 'markRead']);
    Route::post('/notifikasi/read-all', [NotifikasiController::class, 'markAllRead']);

    // Pembayaran Midtrans
    Route::get('/pembayaran/tagihan', [PembayaranController::class, 'tagihan']);
    Route::post('/pembayaran/checkout', [PembayaranController::class, 'checkout']);
    Route::post('/pembayaran/{orderId}/cek-status', [PembayaranController::class, 'cekStatus']);

    // Laporan / Hubungi Admin
    Route::get('/laporan', [LaporanController::class, 'index']);
    Route::post('/laporan', [LaporanController::class, 'store']);
});
