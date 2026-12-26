<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Absensi;
use App\Models\AbsensiDetail;
use App\Models\MataKuliah;
use App\Services\FcmService;
use Illuminate\Http\Request;

class AbsensiController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        $query = Absensi::with([
            'mataKuliah:id,nama_mata_kuliah,kode_mata_kuliah',
            'mataKuliah.mahasiswas:id,name,nim_nidn',
            'dosen:id,name',
            'details.mahasiswa:id,name,nim_nidn',
        ])->latest();

        if ($user->role === 'dosen') {
            $query->where('dosen_id', $user->id);
        } elseif ($user->role === 'mahasiswa') {
            $enrolledIds = $user->kelasDiikuti()->pluck('mata_kuliahs.id');
            $query->whereIn('mata_kuliah_id', $enrolledIds);
        }

        if ($request->filled('mata_kuliah_id')) {
            $query->where('mata_kuliah_id', $request->query('mata_kuliah_id'));
        }

        $sessions = $query->get()->map(function ($absensi) use ($user) {
            $hadir = $absensi->details->where('status', 'hadir')->count();
            $izin = $absensi->details->whereIn('status', ['izin', 'sakit'])->count();
            $myRecord = $absensi->details->firstWhere('mahasiswa_id', $user->id);

            $absensi->setAttribute('jumlah_hadir', $hadir);
            $absensi->setAttribute('jumlah_izin', $izin);
            $absensi->setAttribute('status_saya', $myRecord?->status);

            return $absensi;
        });

        return response()->json([
            'message' => 'Daftar sesi absensi',
            'data' => $sessions,
        ]);
    }

    public function store(Request $request, FcmService $fcm)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json(['message' => 'Hanya dosen yang boleh membuka absensi'], 403);
        }

        $validated = $request->validate([
            'mata_kuliah_id' => 'required|exists:mata_kuliahs,id',
            'judul_sesi' => 'required|string|max:255',
            'pertemuan' => 'nullable|integer|min:1|max:32',
            'tanggal' => 'nullable|date',
        ]);

        $mk = MataKuliah::with('mahasiswas')->findOrFail($validated['mata_kuliah_id']);
        if ($request->user()->role === 'dosen' && $mk->dosen_id !== $request->user()->id) {
            return response()->json(['message' => 'Anda bukan pengampu mata kuliah ini'], 403);
        }

        $absensi = Absensi::create([
            'mata_kuliah_id' => $validated['mata_kuliah_id'],
            'dosen_id' => $request->user()->id,
            'judul_sesi' => $validated['judul_sesi'],
            'pertemuan' => $validated['pertemuan'] ?? 1,
            'tanggal' => $validated['tanggal'] ?? now()->toDateString(),
            'status_sesi' => 'buka',
        ]);

        $absensi->load('mataKuliah');

        if ($mk->mahasiswas->isNotEmpty()) {
            $fcm->sendToUsers(
                $mk->mahasiswas,
                'Absensi Dibuka: ' . $mk->nama_mata_kuliah,
                $absensi->judul_sesi . ' sudah dibuka, silakan konfirmasi kehadiran.',
                'absensi',
                (string) $absensi->id
            );
        }

        return response()->json([
            'message' => 'Sesi absensi berhasil dibuka',
            'data' => $absensi->load(['mataKuliah', 'details.mahasiswa:id,name,nim_nidn']),
        ], 201);
    }

    public function tandaiHadir(Request $request, $id)
    {
        $absensi = Absensi::findOrFail($id);
        $user = $request->user();

        if ($user->role === 'mahasiswa') {
            if ($absensi->status_sesi !== 'buka') {
                return response()->json(['message' => 'Sesi absensi sudah ditutup'], 422);
            }

            $status = $request->input('status', 'hadir');
            if (!in_array($status, ['hadir', 'izin', 'sakit'], true)) {
                $status = 'hadir';
            }

            $detail = AbsensiDetail::updateOrCreate(
                ['absensi_id' => $absensi->id, 'mahasiswa_id' => $user->id],
                ['status' => $status, 'waktu_absen' => now()]
            );

            return response()->json([
                'message' => 'Kehadiran berhasil dicatat (' . $status . ')',
                'data' => $detail,
            ]);
        }

        $validated = $request->validate([
            'mahasiswa_id' => 'required|exists:users,id',
            'status' => 'required|in:hadir,izin,sakit,alpha',
        ]);

        $detail = AbsensiDetail::updateOrCreate(
            ['absensi_id' => $absensi->id, 'mahasiswa_id' => $validated['mahasiswa_id']],
            ['status' => $validated['status'], 'waktu_absen' => now()]
        );

        return response()->json([
            'message' => 'Status absensi mahasiswa diperbarui',
            'data' => $detail->load('mahasiswa:id,name,nim_nidn'),
        ]);
    }

    public function tutup(Request $request, $id)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json(['message' => 'Akses ditolak'], 403);
        }

        $absensi = Absensi::findOrFail($id);
        $newStatus = $absensi->status_sesi === 'buka' ? 'tutup' : 'buka';
        $absensi->update(['status_sesi' => $newStatus]);

        return response()->json([
            'message' => 'Status sesi absensi diubah menjadi ' . $newStatus,
            'data' => $absensi,
        ]);
    }
}
