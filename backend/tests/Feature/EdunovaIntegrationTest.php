<?php

namespace Tests\Feature;

use App\Models\MataKuliah;
use App\Models\Tagihan;
use App\Models\User;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Illuminate\Http\UploadedFile;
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
        $this->get('/admin/reports')->assertOk()->assertSee('Laporan & Pesan Bantuan Pengguna', false);

        // Test remote setup migrate & reset-to-admin trigger protection
        config(['services.deploy.setup_key' => 'secret-test-key']);
        $this->get('/setup/migrate?key=wrong')->assertForbidden();
        $this->get('/setup/migrate?key=secret-test-key&reset_to_admin=1&seed=1')
            ->assertOk()
            ->assertJsonPath('status', 'ok');
        $this->assertSame(1, User::where('role', 'admin')->count());
        $this->assertSame(0, User::where('role', '!=', 'admin')->count());
        $this->assertSame(0, MataKuliah::count());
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

        // 3. New Dosen & Mahasiswa initially have 0 scoped classes; Dosen cannot create classes (Admin-only)
        $this->withToken($dosenToken)->getJson('/api/mata-kuliah')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->app['auth']->forgetGuards();
        $this->withToken($mhsToken)->getJson('/api/mata-kuliah')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->app['auth']->forgetGuards();
        $this->withToken($dosenToken)->postJson('/api/mata-kuliah', [
            'nama_mata_kuliah' => 'Pemrograman Mobile',
            'kode_mata_kuliah' => 'SI599',
        ])->assertForbidden();

        // Admin assigns a new course to this Dosen
        $admin = User::where('role', 'admin')->firstOrFail();
        $adminToken = $admin->createToken('test-admin')->plainTextToken;

        $this->app['auth']->forgetGuards();
        $mkResp = $this->withToken($adminToken)->postJson('/api/mata-kuliah', [
            'nama_mata_kuliah' => 'Pemrograman Mobile',
            'kode_mata_kuliah' => 'SI599',
            'sks' => 3,
            'hari' => 'Kamis',
            'jam' => '09.00 - 11.00',
            'ruangan' => 'Lab 3',
            'semester' => 5,
        ]);
        $mkResp->assertCreated()->assertJsonStructure(['data' => ['id', 'kode_gabung']]);
        $mkId = $mkResp->json('data.id');
        $kodeGabung = $mkResp->json('data.kode_gabung');

        $dosenUser = User::where('email', 'dosen.baru@edunova.ac.id')->firstOrFail();
        $this->app['auth']->forgetGuards();
        $this->actingAs($admin)->post("/admin/mata-kuliah/{$mkId}/dosen", [
            'dosen_id' => $dosenUser->id,
        ])->assertRedirect();

        $this->app['auth']->forgetGuards();
        $materiResp = $this->withToken($dosenToken)->postJson('/api/materi', [
            'mata_kuliah_id' => $mkId,
            'judul' => 'Pengenalan Flutter',
            'deskripsi' => 'Isi materi lengkap untuk halaman baca.',
            'pertemuan' => 1,
        ]);
        $materiResp->assertCreated();
        $materiId = $materiResp->json('data.id');

        $soalPdf = UploadedFile::fake()->create('soal_integrasi.pdf', 8, 'application/pdf');
        $tugasResp = $this->withToken($dosenToken)->post('/api/tugas', [
            'judul' => 'Tugas Integrasi',
            'deskripsi' => 'Selesaikan integrasi API',
            'deadline' => now()->addDays(5)->toDateString(),
            'mata_kuliah_id' => $mkId,
            'file' => $soalPdf,
        ]);
        $tugasResp->assertCreated();
        $tugasId = $tugasResp->json('data.id');
        $soalUrl = $tugasResp->json('data.file_lampiran');
        $this->assertNotEmpty($soalUrl);
        $this->get(parse_url($soalUrl, PHP_URL_PATH))->assertOk();

        // 3b. Mahasiswa filters available courses by semester, enrolls, receives class announcement, and can drop
        $this->app['auth']->forgetGuards();
        $this->withToken($mhsToken)->postJson('/api/pengumpulan', [
            'tugas_id' => $tugasId,
            'jawaban' => 'Belum gabung kelas',
        ])->assertForbidden();

        $this->withToken($mhsToken)->getJson('/api/mata-kuliah/tersedia?semester=5')
            ->assertOk()
            ->assertJsonFragment(['kode_gabung' => $kodeGabung]);

        $this->withToken($mhsToken)->postJson('/api/mata-kuliah/join', [
            'mata_kuliah_id' => $mkId,
        ])->assertCreated();

        $this->withToken($mhsToken)->getJson('/api/mata-kuliah')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        // Dosen posts a class-specific announcement
        $this->app['auth']->forgetGuards();
        $this->withToken($dosenToken)->postJson('/api/pengumuman', [
            'mata_kuliah_id' => $mkId,
            'judul' => 'Info Kelas Mobile',
            'isi' => 'Besok kuis di awal perkuliahan.',
        ])->assertCreated();

        $this->app['auth']->forgetGuards();
        $this->withToken($mhsToken)->getJson('/api/pengumuman')
            ->assertOk()
            ->assertJsonFragment(['judul' => 'Info Kelas Mobile']);

        // Mahasiswa can also leave/drop a class and rejoin
        $this->withToken($mhsToken)->deleteJson("/api/mata-kuliah/{$mkId}/leave")->assertOk();
        $this->withToken($mhsToken)->getJson('/api/mata-kuliah')->assertOk()->assertJsonCount(0, 'data');
        $this->withToken($mhsToken)->getJson('/api/dashboard/mahasiswa')
            ->assertOk()
            ->assertJsonCount(0, 'data.pengumuman');
        $this->withToken($mhsToken)->postJson('/api/mata-kuliah/join', ['mata_kuliah_id' => $mkId])->assertCreated();

        // Built-in material reader works without external domain errors
        $this->get("/materi/{$materiId}/baca")
            ->assertOk()
            ->assertSee('Pengenalan Flutter');

        // 4. Mahasiswa submits task with file stored persistently in DB & Dosen downloads + grades it
        $this->app['auth']->forgetGuards();
        $fakePdf = UploadedFile::fake()->create('jawaban_test.pdf', 12, 'application/pdf');
        $subResp = $this->withToken($mhsToken)->post('/api/pengumpulan', [
            'tugas_id' => $tugasId,
            'jawaban' => 'Sudah dikerjakan dengan baik',
            'file' => $fakePdf,
        ]);
        $subResp->assertCreated();
        $subId = $subResp->json('data.id');
        $fileUrl = $subResp->json('data.file_tugas');
        $this->assertNotEmpty($fileUrl);
        $filePath = parse_url($fileUrl, PHP_URL_PATH);
        $this->get($filePath)->assertOk();

        // 4b. User sends report/help message & Admin replies
        $laporanResp = $this->withToken($mhsToken)->postJson('/api/laporan', [
            'judul' => 'Kendala Download',
            'kategori' => 'bug',
            'pesan' => 'Mohon bantu cek akses materi.',
        ]);
        $laporanResp->assertCreated();
        $laporanId = $laporanResp->json('data.id');

        $this->withToken($mhsToken)->getJson('/api/laporan')
            ->assertOk()
            ->assertJsonFragment(['judul' => 'Kendala Download']);

        $admin = User::where('role', 'admin')->firstOrFail();
        $this->actingAs($admin)->post("/admin/reports/{$laporanId}/reply", [
            'status' => 'selesai',
            'balasan_admin' => 'Sudah diperbaiki, silakan coba kembali.',
        ])->assertRedirect();

        $this->app['auth']->forgetGuards();
        $this->withToken($mhsToken)->getJson('/api/laporan')
            ->assertOk()
            ->assertJsonFragment([
                'status' => 'selesai',
                'balasan_admin' => 'Sudah diperbaiki, silakan coba kembali.',
            ]);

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
