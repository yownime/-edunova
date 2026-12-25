<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MataKuliah;
use App\Models\Materi;
use App\Models\Notifikasi;
use App\Models\Pengumpulan;
use App\Models\Pengumuman;
use App\Models\Tagihan;
use App\Models\Tugas;
use App\Models\User;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function dosen(Request $request)
    {
        $user = $request->user();

        $kelasSaya = MataKuliah::where('dosen_id', $user->id)->count();
        $totalKelas = $kelasSaya > 0 ? $kelasSaya : MataKuliah::count();
        $totalMahasiswa = User::where('role', 'mahasiswa')->count();
        $tugasAktif = Tugas::where('status', 'aktif')->count();
        $pengumpulanPerluNilai = Pengumpulan::where('status', 'terkirim')->count();
        $totalPengumuman = Pengumuman::count();
        $unreadNotif = Notifikasi::where(function ($q) use ($user) {
            $q->where('user_id', $user->id)
                ->orWhere(fn ($q2) => $q2->whereNull('user_id')->whereIn('target_role', ['semua', 'dosen']));
        })->where('is_read', false)->count();

        $materiTerbaru = Materi::with('mataKuliah:id,nama_mata_kuliah')
            ->latest()
            ->limit(3)
            ->get();

        $pengumpulanTerbaru = Pengumpulan::with(['tugas:id,judul', 'mahasiswa:id,name'])
            ->latest()
            ->limit(4)
            ->get();

        return response()->json([
            'message' => 'Ringkasan dashboard dosen',
            'data' => [
                'stats' => [
                    'kelas_saya' => $totalKelas,
                    'total_mahasiswa' => $totalMahasiswa,
                    'tugas_aktif' => $tugasAktif,
                    'perlu_dinilai' => $pengumpulanPerluNilai,
                    'pengumuman' => $totalPengumuman,
                    'unread_notifikasi' => $unreadNotif,
                ],
                'materi_terbaru' => $materiTerbaru,
                'pengumpulan_terbaru' => $pengumpulanTerbaru,
            ],
        ]);
    }

    public function mahasiswa(Request $request)
    {
        $user = $request->user();

        $jadwalHariIni = MataKuliah::with('dosen:id,name')->orderBy('jam')->get();
        $pengumuman = Pengumuman::with('user:id,name')
            ->whereIn('target_role', ['semua', 'mahasiswa'])
            ->latest()
            ->limit(5)
            ->get();
        $tugasAktif = Tugas::with('mataKuliah:id,nama_mata_kuliah')
            ->whereDoesntHave('pengumpulans', fn ($q) => $q->where('mahasiswa_id', $user->id))
            ->count();
        $tagihanBelumBayar = Tagihan::where('mahasiswa_id', $user->id)
            ->where('status', '!=', 'lunas')
            ->count();
        $unreadNotif = Notifikasi::where(function ($q) use ($user) {
            $q->where('user_id', $user->id)
                ->orWhere(fn ($q2) => $q2->whereNull('user_id')->whereIn('target_role', ['semua', 'mahasiswa']));
        })->where('is_read', false)->count();

        return response()->json([
            'message' => 'Ringkasan dashboard mahasiswa',
            'data' => [
                'stats' => [
                    'total_mata_kuliah' => $jadwalHariIni->count(),
                    'tugas_belum_kumpul' => $tugasAktif,
                    'tagihan_aktif' => $tagihanBelumBayar,
                    'unread_notifikasi' => $unreadNotif,
                ],
                'jadwal' => $jadwalHariIni,
                'pengumuman' => $pengumuman,
            ],
        ]);
    }
}
