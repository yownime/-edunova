<?php

namespace Tests\Feature;

use App\Models\MataKuliah;
use App\Models\Tagihan;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class EdunovaIntegrationTest extends TestCase
{
    use DatabaseTransactions;

    public function test_web_admin_login_and_pages_work(): void
    {
        $this->seed();

        $this->get('/')->assertOk()->assertSee('EDUNOVA ACADEMY');
        $this->get('/admin')->assertRedirect('/admin/login');
        $this->get('/admin/login')->assertOk();

        $resp = $this->post('/admin/login', [
            'email' => 'admin@edunova.ac.id',
            'password' => 'password123',
        ]);
        $resp->assertRedirect('/admin');

        $this->get('/admin')->assertOk()->assertSee('Dashboard Portal Akademik');
        $this->get('/admin/users')->assertOk()->assertSee('Manajemen Users');
        $this->get('/admin/akademik')->assertOk()->assertSee('Manajemen Akademik');
        $this->get('/admin/pembayaran')->assertOk()->assertSee('Midtrans');
        $this->get('/admin/notifikasi')->assertOk()->assertSee('Push Notification Center');

        // Test remote setup migrate trigger protection
        config(['services.deploy.setup_key' => 'secret-test-key']);
        $this->get('/setup/migrate?key=wrong')->assertForbidden();
        $this->get('/setup/migrate?key=secret-test-key&seed=0')
            ->assertOk()
            ->assertJsonPath('status', 'ok');
    }

    public function test_firebase_sync_dosen_mahasiswa_academic_and_midtrans_flow(): void
    {
        $this->seed();

        // 1. Firebase Google sync for Dosen
        $dosenSync = $this->postJson('/api/auth/firebase-sync', [
            'firebase_uid' => 'uid-dosen-test-1',
            'email' => 'dosen.baru@edunova.ac.id',
            'name' => 'Dr. Test Dosen',
            'role' => 'dosen',
            'auth_provider' => 'google',
            'fcm_token' => 'fcm-token-dosen-123',
        ]);
        $dosenSync->assertOk()->assertJsonStructure(['token', 'user' => ['id', 'role']]);
        $dosenToken = $dosenSync->json('token');

        // 2. Firebase Google sync for Mahasiswa (auto-creates UKT & Lab Tagihan)
        $mhsSync = $this->postJson('/api/auth/firebase-sync', [
            'firebase_uid' => 'uid-mhs-test-1',
            'email' => 'mhs.baru@edunova.ac.id',
            'name' => 'Mahasiswa Google Test',
            'role' => 'mahasiswa',
            'auth_provider' => 'google',
            'fcm_token' => 'fcm-token-mhs-123',
        ]);
        $mhsSync->assertOk()->assertJsonPath('user.role', 'mahasiswa');
        $mhsToken = $mhsSync->json('token');

        // 3. Dosen creates course, material, task
        $mkResp = $this->withToken($dosenToken)->postJson('/api/mata-kuliah', [
            'nama_mata_kuliah' => 'Pemrograman Mobile',
            'kode_mata_kuliah' => 'SI599',
            'sks' => 3,
            'hari' => 'Kamis',
            'jam' => '09.00 - 11.00',
            'ruangan' => 'Lab 3',
        ]);
        $mkResp->assertCreated();
        $mkId = $mkResp->json('data.id');

        $tugasResp = $this->withToken($dosenToken)->postJson('/api/tugas', [
            'judul' => 'Tugas Integrasi',
            'deskripsi' => 'Selesaikan integrasi API',
            'deadline' => now()->addDays(5)->toDateString(),
            'mata_kuliah_id' => $mkId,
        ]);
        $tugasResp->assertCreated();
        $tugasId = $tugasResp->json('data.id');

        // 4. Mahasiswa submits task & Dosen grades it
        $this->app['auth']->forgetGuards();
        $subResp = $this->withToken($mhsToken)->postJson('/api/pengumpulan', [
            'tugas_id' => $tugasId,
            'jawaban' => 'Sudah dikerjakan dengan baik',
        ]);
        $subResp->assertCreated();
        $subId = $subResp->json('data.id');

        $this->app['auth']->forgetGuards();
        $gradeResp = $this->withToken($dosenToken)->putJson("/api/pengumpulan/{$subId}/nilai", [
            'nilai' => 92,
            'feedback' => 'Sempurna',
        ]);
        $gradeResp->assertOk()->assertJsonPath('data.nilai', 92);

        // 5. Mahasiswa checks Nilai rekap
        $this->app['auth']->forgetGuards();
        $this->withToken($mhsToken)->getJson('/api/nilai/rekap')
            ->assertOk()
            ->assertJsonStructure(['data' => ['ipk', 'total_sks', 'mata_kuliah']]);

        // 6. Mahasiswa checks Tagihan & pays via Midtrans flow (simulated locally in test)
        config(['services.midtrans.server_key' => '']);
        $tagihanResp = $this->withToken($mhsToken)->getJson('/api/pembayaran/tagihan');
        $tagihanResp->assertOk();
        $tagihanId = $tagihanResp->json('data.0.id');
        $this->assertNotNull($tagihanId);

        $checkoutResp = $this->withToken($mhsToken)->postJson('/api/pembayaran/checkout', [
            'tagihan_id' => $tagihanId,
        ]);
        $checkoutResp->assertCreated();
        $orderId = $checkoutResp->json('data.order_id');

        $cekResp = $this->withToken($mhsToken)->postJson("/api/pembayaran/{$orderId}/cek-status", [
            'simulate_paid' => true,
        ]);
        $cekResp->assertOk()
            ->assertJsonPath('data.transaction_status', 'settlement')
            ->assertJsonPath('data.tagihan.status', 'lunas');
    }
}
