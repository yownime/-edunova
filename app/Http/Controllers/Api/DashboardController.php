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
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function dosen(Request $request)
    {
        $user = $request->user();

        $myCourses = MataKuliah::where('dosen_id', $user->id)->pluck('id');
        $totalKelas = $myCourses->count();
        $totalMahasiswa = $myCourses->isEmpty()
            ? 0
            : DB::table('kelas_mahasiswa')->whereIn('mata_kuliah_id', $myCourses)->distinct('mahasiswa_id')->count('mahasiswa_id');

        $tugasAktif = Tugas::where('dosen_id', $user->id)->where('status', 'aktif')->count();
        $pengumpulanPerluNilai = Pengumpulan::whereHas('tugas', fn ($q) => $q->where('dosen_id', $user->id))
            ->where('status', 'terkirim')
            ->count();
        $totalPengumuman = Pengumuman::where('user_id', $user->id)
            ->orWhereIn('target_role', ['semua', 'dosen'])
            ->count();

        $unreadNotif = Notifikasi::where(function ($q) use ($user) {
            $q->where('user_id', $user->id)
                ->orWhere(fn ($q2) => $q2->whereNull('user_id')->whereIn('target_role', ['semua', 'dosen']));
        })->where('is_read', false)->count();

        $baseUrl = $request->getSchemeAndHttpHost();
        $materiTerbaru = Materi::with('mataKuliah:id,nama_mata_kuliah')
            ->where('dosen_id', $user->id)
            ->latest()
            ->limit(3)
            ->get()
            ->map(function ($m) use ($baseUrl) {
                $url = !empty($m->file_path)
                    ? (str_starts_with($m->file_path, 'http') ? $m->file_path : rtrim($baseUrl, '/') . '/' . ltrim($m->file_path, '/'))
                    : (!empty($m->link_url) && !str_contains($m->link_url, 'edunova.ac.id')
                        ? $m->link_url
                        : rtrim($baseUrl, '/') . '/materi/' . $m->id . '/baca');
                $m->setAttribute('download_url', $url);
                return $m;
            });

        $pengumpulanTerbaru = Pengumpulan::with(['tugas:id,judul', 'mahasiswa:id,name'])
            ->whereHas('tugas', fn ($q) => $q->where('dosen_id', $user->id))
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

        $jadwalHariIni = $user->kelasDiikuti()->with('dosen:id,name')->orderBy('jam')->get();
        $enrolledIds = $jadwalHariIni->pluck('id');

        $pengumuman = Pengumuman::with([
            'user:id,name',
            'mataKuliah:id,nama_mata_kuliah,kode_mata_kuliah',
        ])
            ->where(function ($q) use ($enrolledIds) {
                $q->where(function ($g) {
                    $g->whereNull('mata_kuliah_id')
                        ->whereIn('target_role', ['semua', 'mahasiswa']);
                });
                if ($enrolledIds->isNotEmpty()) {
                    $q->orWhereIn('mata_kuliah_id', $enrolledIds);
                }
            })
            ->latest()
            ->limit(5)
            ->get();

        $tugasAktif = $enrolledIds->isEmpty()
            ? 0
            : Tugas::whereIn('mata_kuliah_id', $enrolledIds)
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
