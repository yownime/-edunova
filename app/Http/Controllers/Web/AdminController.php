<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\Absensi;
use App\Models\Laporan;
use App\Models\MataKuliah;
use App\Models\Materi;
use App\Models\Notifikasi;
use App\Models\Pembayaran;
use App\Models\Pengumpulan;
use App\Models\Pengumuman;
use App\Models\Tagihan;
use App\Models\Tugas;
use App\Models\User;
use App\Services\FcmService;
use App\Services\MidtransService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class AdminController extends Controller
{
    public function showLogin()
    {
        if (Auth::check() && Auth::user()->role === 'admin') {
            return redirect()->route('admin.dashboard');
        }

        return view('admin.login');
    }

    public function login(Request $request)
    {
        $credentials = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        if (!Auth::attempt($credentials)) {
            return back()->withErrors(['email' => 'Email atau password salah.'])->withInput();
        }

        if (Auth::user()->role !== 'admin') {
            Auth::logout();
            return back()->withErrors(['email' => 'Akun ini bukan administrator.'])->withInput();
        }

        $request->session()->regenerate();
        return redirect()->route('admin.dashboard');
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        return redirect()->route('admin.login');
    }

    public function dashboard(FcmService $fcm, MidtransService $midtrans)
    {
        $stats = [
            'total_users' => User::count(),
            'total_dosen' => User::where('role', 'dosen')->count(),
            'total_mahasiswa' => User::where('role', 'mahasiswa')->count(),
            'total_matkul' => MataKuliah::count(),
            'total_materi' => Materi::count(),
            'total_tugas' => Tugas::count(),
            'total_pengumpulan' => Pengumpulan::count(),
            'total_absensi' => Absensi::count(),
            'tagihan_lunas' => Tagihan::where('status', 'lunas')->count(),
            'tagihan_belum' => Tagihan::where('status', '!=', 'lunas')->count(),
            'total_pemasukan' => Pembayaran::whereIn('transaction_status', ['settlement', 'capture'])->sum('gross_amount'),
            'total_notifikasi' => Notifikasi::count(),
        ];

        $recentPayments = Pembayaran::with(['mahasiswa', 'tagihan'])->latest()->limit(6)->get();
        $recentSubmissions = Pengumpulan::with(['mahasiswa', 'tugas.mataKuliah'])->latest()->limit(6)->get();
        $fcmConfigured = $fcm->isConfigured();
        $midtransConfigured = $midtrans->isConfigured();
        $activeFcmUsers = User::whereNotNull('fcm_token')->where('fcm_token', '!=', '')->count();

        return view('admin.dashboard', compact(
            'stats',
            'recentPayments',
            'recentSubmissions',
            'fcmConfigured',
            'midtransConfigured',
            'activeFcmUsers'
        ));
    }

    public function users()
    {
        $users = User::latest()->get();
        return view('admin.users', compact('users'));
    }

    public function storeUser(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'password' => 'required|string|min:6',
            'role' => 'required|in:admin,dosen,mahasiswa',
            'nim_nidn' => 'nullable|string|max:50',
            'prodi' => 'nullable|string|max:100',
        ]);

        User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => Hash::make($validated['password']),
            'role' => $validated['role'],
            'auth_provider' => 'email',
            'nim_nidn' => $validated['nim_nidn'] ?? null,
            'prodi' => $validated['prodi'] ?? 'Sistem Informasi',
        ]);

        return back()->with('success', 'User berhasil ditambahkan ke MySQL.');
    }

    public function deleteUser($id)
    {
        $user = User::findOrFail($id);
        if ($user->id === Auth::id()) {
            return back()->with('error', 'Tidak dapat menghapus akun admin yang sedang aktif.');
        }
        $user->delete();
        return back()->with('success', 'User berhasil dihapus.');
    }

    public function akademik()
    {
        $dosens = User::where('role', 'dosen')->get();
        $mataKuliahs = MataKuliah::with('dosen')->withCount(['materis', 'tugas', 'mahasiswas'])->latest()->get();
        $materis = Materi::with(['mataKuliah', 'dosen'])->latest()->get();
        $tugas = Tugas::with(['mataKuliah', 'dosen'])->withCount('pengumpulans')->latest()->get();
        $pengumpulans = Pengumpulan::with(['mahasiswa', 'tugas.mataKuliah'])->latest()->get();
        $pengumumans = Pengumuman::with('user')->latest()->get();

        return view('admin.akademik', compact(
            'dosens',
            'mataKuliahs',
            'materis',
            'tugas',
            'pengumpulans',
            'pengumumans'
        ));
    }

    public function storeMataKuliah(Request $request)
    {
        $validated = $request->validate([
            'kode_mata_kuliah' => 'required|string|max:50|unique:mata_kuliahs,kode_mata_kuliah',
            'nama_mata_kuliah' => 'required|string|max:255',
            'dosen_id' => 'required|exists:users,id',
            'sks' => 'required|integer|min:1|max:6',
            'hari' => 'required|string|max:30',
            'jam' => 'required|string|max:50',
            'ruangan' => 'required|string|max:100',
            'semester' => 'required|integer|min:1|max:14',
            'deskripsi' => 'nullable|string',
        ]);

        $prefix = strtoupper(substr(preg_replace('/[^A-Za-z0-9]/', '', $validated['kode_mata_kuliah']) ?: 'KLS', 0, 3));
        do {
            $kodeGabung = $prefix . strtoupper(Str::random(3));
        } while (MataKuliah::where('kode_gabung', $kodeGabung)->exists());

        MataKuliah::create([
            ...$validated,
            'kode_gabung' => $kodeGabung,
        ]);
        return back()->with('success', "Mata kuliah berhasil ditambahkan. Kode gabung kelas: {$kodeGabung}");
    }

    public function assignDosen(Request $request, $id)
    {
        $validated = $request->validate([
            'dosen_id' => 'required|exists:users,id',
        ]);

        $mk = MataKuliah::findOrFail($id);
        $mk->update(['dosen_id' => $validated['dosen_id']]);

        return back()->with('success', "Dosen pengampu untuk {$mk->nama_mata_kuliah} berhasil diperbarui.");
    }

    public function deleteMataKuliah($id)
    {
        MataKuliah::findOrFail($id)->delete();
        return back()->with('success', 'Mata kuliah berhasil dihapus.');
    }

    public function storeTugas(Request $request, FcmService $fcm)
    {
        $validated = $request->validate([
            'mata_kuliah_id' => 'required|exists:mata_kuliahs,id',
            'judul' => 'required|string|max:255',
            'deskripsi' => 'required|string',
            'deadline' => 'required|date',
        ]);

        $mk = MataKuliah::findOrFail($validated['mata_kuliah_id']);
        $tugas = Tugas::create([
            ...$validated,
            'dosen_id' => $mk->dosen_id,
            'status' => 'aktif',
        ]);

        $fcm->broadcastByRole(
            'mahasiswa',
            'Tugas Baru: ' . $tugas->judul,
            $mk->nama_mata_kuliah . ' • Deadline ' . $tugas->deadline,
            'tugas',
            (string) $tugas->id
        );

        return back()->with('success', 'Tugas ditambahkan & notifikasi dikirim ke mahasiswa.');
    }

    public function beriNilai(Request $request, $id, FcmService $fcm)
    {
        $validated = $request->validate([
            'nilai' => 'required|numeric|min:0|max:100',
            'feedback' => 'nullable|string',
        ]);

        $pengumpulan = Pengumpulan::with(['tugas', 'mahasiswa'])->findOrFail($id);
        $pengumpulan->update([
            'nilai' => $validated['nilai'],
            'feedback' => $validated['feedback'] ?? null,
            'status' => 'dinilai',
        ]);

        if ($pengumpulan->mahasiswa) {
            $fcm->sendToUser(
                $pengumpulan->mahasiswa,
                'Nilai Baru: ' . ($pengumpulan->tugas->judul ?? 'Tugas'),
                'Nilai Anda: ' . $validated['nilai'],
                'nilai',
                (string) $pengumpulan->id
            );
        }

        return back()->with('success', 'Nilai berhasil disimpan.');
    }

    public function storePengumuman(Request $request, FcmService $fcm)
    {
        $validated = $request->validate([
            'judul' => 'required|string|max:255',
            'isi' => 'required|string',
            'kategori' => 'required|in:akademik,kampus,umum',
            'target_role' => 'required|in:semua,mahasiswa,dosen',
        ]);

        $pengumuman = Pengumuman::create([
            ...$validated,
            'user_id' => Auth::id(),
        ]);

        $fcm->broadcastByRole(
            $validated['target_role'],
            'Pengumuman: ' . $pengumuman->judul,
            mb_strimwidth($pengumuman->isi, 0, 120, '...'),
            'pengumuman',
            (string) $pengumuman->id
        );

        return back()->with('success', 'Pengumuman dipublikasikan & notifikasi dikirim.');
    }

    public function pembayaran(MidtransService $midtrans)
    {
        $mahasiswas = User::where('role', 'mahasiswa')->get();
        $tagihans = Tagihan::with('mahasiswa')->latest()->get();
        $pembayarans = Pembayaran::with(['mahasiswa', 'tagihan'])->latest()->get();
        $midtransConfigured = $midtrans->isConfigured();

        return view('admin.pembayaran', compact('mahasiswas', 'tagihans', 'pembayarans', 'midtransConfigured'));
    }

    public function storeTagihan(Request $request, FcmService $fcm)
    {
        $validated = $request->validate([
            'target_mahasiswa' => 'required|string',
            'judul' => 'required|string|max:255',
            'deskripsi' => 'nullable|string',
            'kategori' => 'required|in:ukt,praktikum,sertifikasi',
            'nominal' => 'required|integer|min:1000',
            'jatuh_tempo' => 'required|date',
        ]);

        $targets = $validated['target_mahasiswa'] === 'all'
            ? User::where('role', 'mahasiswa')->get()
            : User::where('id', $validated['target_mahasiswa'])->get();

        $prefix = strtoupper(substr($validated['kategori'], 0, 3));

        foreach ($targets as $mhs) {
            $tagihan = Tagihan::create([
                'mahasiswa_id' => $mhs->id,
                'kode_tagihan' => $prefix . '-' . now()->format('ymd') . '-' . $mhs->id . random_int(10, 99),
                'judul' => $validated['judul'],
                'deskripsi' => $validated['deskripsi'] ?? null,
                'kategori' => $validated['kategori'],
                'nominal' => $validated['nominal'],
                'jatuh_tempo' => $validated['jatuh_tempo'],
                'status' => 'belum_bayar',
            ]);

            $fcm->sendToUser(
                $mhs,
                'Tagihan Baru: ' . $tagihan->judul,
                'Nominal Rp ' . number_format($tagihan->nominal, 0, ',', '.') . ' • Jatuh tempo ' . $tagihan->jatuh_tempo,
                'pembayaran',
                (string) $tagihan->id
            );
        }

        return back()->with('success', 'Tagihan berhasil dibuat untuk ' . $targets->count() . ' mahasiswa.');
    }

    public function konfirmasiPembayaran(Request $request, $id, MidtransService $midtrans, FcmService $fcm)
    {
        $pembayaran = Pembayaran::with(['tagihan', 'mahasiswa'])->findOrFail($id);
        $apiCtrl = app(\App\Http\Controllers\Api\PembayaranController::class);

        if ($midtrans->isConfigured() && !$request->boolean('force_simulate')) {
            $resp = $midtrans->checkTransactionStatus($pembayaran->order_id);
            if ($resp) {
                $apiCtrl->applyMidtransStatus($pembayaran, $resp, $fcm);
                return back()->with('success', 'Status Midtrans disinkronkan: ' . ($resp['transaction_status'] ?? 'ok'));
            }
        }

        $apiCtrl->applyMidtransStatus($pembayaran, [
            'transaction_status' => 'settlement',
            'payment_type' => 'admin_verified_sandbox',
            'status_message' => 'Verified via Admin Dashboard',
        ], $fcm);

        return back()->with('success', 'Pembayaran ' . $pembayaran->order_id . ' ditandai LUNAS.');
    }

    public function notifikasi(FcmService $fcm)
    {
        $notifikasis = Notifikasi::with('user')->latest()->limit(50)->get();
        $fcmConfigured = $fcm->isConfigured();
        $activeTokens = User::whereNotNull('fcm_token')->where('fcm_token', '!=', '')->count();

        return view('admin.notifikasi', compact('notifikasis', 'fcmConfigured', 'activeTokens'));
    }

    public function sendBroadcast(Request $request, FcmService $fcm)
    {
        $validated = $request->validate([
            'target_role' => 'required|in:semua,mahasiswa,dosen',
            'judul' => 'required|string|max:255',
            'pesan' => 'required|string',
            'tipe' => 'required|in:umum,akademik,pengumuman,pembayaran',
        ]);

        $res = $fcm->broadcastByRole(
            $validated['target_role'],
            $validated['judul'],
            $validated['pesan'],
            $validated['tipe']
        );

        $msg = 'Notifikasi tersimpan di database.';
        if ($res['configured']) {
            $msg .= " Terkirim via FCM ke {$res['sent_count']}/{$res['target_tokens']} perangkat.";
        } else {
            $msg .= ' (File firebase-service-account.json belum ditaruh, sehingga hanya tersimpan ke notifikasi in-app MySQL).';
        }

        return back()->with('success', $msg);
    }

    public function reports()
    {
        $laporans = Laporan::with('user')->latest()->get();
        $baruCount = $laporans->where('status', 'baru')->count();
        $diprosesCount = $laporans->where('status', 'diproses')->count();
        $selesaiCount = $laporans->where('status', 'selesai')->count();

        return view('admin.reports', compact('laporans', 'baruCount', 'diprosesCount', 'selesaiCount'));
    }

    public function replyReport(Request $request, int $id, FcmService $fcm)
    {
        $validated = $request->validate([
            'status' => 'required|in:baru,diproses,selesai',
            'balasan_admin' => 'required|string',
        ]);

        $laporan = Laporan::with('user')->findOrFail($id);
        $laporan->update([
            'status' => $validated['status'],
            'balasan_admin' => $validated['balasan_admin'],
            'replied_at' => now(),
        ]);

        if ($laporan->user) {
            $fcm->sendToUser(
                $laporan->user,
                'Balasan Admin: ' . $laporan->judul,
                $validated['balasan_admin'],
                'umum',
                (string) $laporan->id
            );
        }

        return back()->with('success', 'Balasan laporan berhasil dikirim ke pengguna.');
    }

    public function runMigrate()
    {
        Artisan::call('migrate', ['--force' => true]);
        Artisan::call('db:seed', ['--force' => true]);
        Artisan::call('optimize:clear');

        return back()->with('success', 'Database migrate & seeder berhasil disinkronkan.');
    }
}
