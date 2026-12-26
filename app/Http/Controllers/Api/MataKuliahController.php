<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MataKuliah;
use App\Services\FcmService;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class MataKuliahController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();

        $query = MataKuliah::with('dosen:id,name,nim_nidn')
            ->withCount(['materis', 'tugas', 'absensis', 'mahasiswas'])
            ->orderBy('hari')
            ->orderBy('jam');

        if ($user->role === 'dosen') {
            $query->where('dosen_id', $user->id);
        } elseif ($user->role === 'mahasiswa') {
            $enrolledIds = $user->kelasDiikuti()->pluck('mata_kuliahs.id');
            $query->whereIn('id', $enrolledIds);
        }

        return response()->json([
            'message' => 'Daftar mata kuliah',
            'data' => $query->get(),
        ]);
    }

    public function jadwal(Request $request)
    {
        $user = $request->user();
        $hari = $request->query('hari');

        $query = MataKuliah::with('dosen:id,name')->orderBy('jam');

        if ($user->role === 'dosen') {
            $query->where('dosen_id', $user->id);
        } elseif ($user->role === 'mahasiswa') {
            $enrolledIds = $user->kelasDiikuti()->pluck('mata_kuliahs.id');
            $query->whereIn('id', $enrolledIds);
        }

        if (!empty($hari)) {
            $query->where('hari', $hari);
        }

        return response()->json([
            'message' => 'Jadwal perkuliahan',
            'data' => $query->get(),
        ]);
    }

    public function tersedia(Request $request)
    {
        $user = $request->user();
        $enrolledIds = $user->kelasDiikuti()->pluck('mata_kuliahs.id')->flip();
        $semester = $request->query('semester');

        $query = MataKuliah::with('dosen:id,name')
            ->withCount('mahasiswas')
            ->orderBy('semester')
            ->orderBy('nama_mata_kuliah');

        if ($semester !== null && $semester !== '') {
            $query->where('semester', (int) $semester);
        }

        $courses = $query->get()->map(function ($mk) use ($enrolledIds) {
            $mk->setAttribute('sudah_gabung', $enrolledIds->has($mk->id));
            return $mk;
        });

        $semesters = MataKuliah::select('semester')
            ->distinct()
            ->orderBy('semester')
            ->pluck('semester');

        return response()->json([
            'message' => 'Daftar kelas tersedia',
            'semesters' => $semesters,
            'data' => $courses,
        ]);
    }

    public function join(Request $request, FcmService $fcm)
    {
        if ($request->user()->role !== 'mahasiswa') {
            return response()->json(['message' => 'Hanya mahasiswa yang dapat mengambil/gabung kelas'], 403);
        }

        $validated = $request->validate([
            'kode_gabung' => 'nullable|string|max:20',
            'mata_kuliah_id' => 'nullable|exists:mata_kuliahs,id',
        ]);

        if (empty($validated['kode_gabung']) && empty($validated['mata_kuliah_id'])) {
            return response()->json(['message' => 'Masukkan kode gabung atau pilih kelas terlebih dahulu'], 422);
        }

        $mk = !empty($validated['kode_gabung'])
            ? MataKuliah::with('dosen')->where('kode_gabung', strtoupper(trim($validated['kode_gabung'])))->first()
            : MataKuliah::with('dosen')->find($validated['mata_kuliah_id']);

        if (!$mk) {
            return response()->json(['message' => 'Kode kelas tidak ditemukan. Periksa kembali kode dari dosen.'], 404);
        }

        $already = $request->user()->kelasDiikuti()->where('mata_kuliah_id', $mk->id)->exists();
        if ($already) {
            return response()->json(['message' => 'Anda sudah tergabung di kelas ' . $mk->nama_mata_kuliah], 200);
        }

        $request->user()->kelasDiikuti()->attach($mk->id, ['joined_at' => now()]);

        if ($mk->dosen) {
            $fcm->sendToUser(
                $mk->dosen,
                'Mahasiswa Bergabung ke Kelas',
                $request->user()->name . ' bergabung ke kelas ' . $mk->nama_mata_kuliah,
                'umum',
                (string) $mk->id
            );
        }

        return response()->json([
            'message' => 'Berhasil bergabung ke kelas ' . $mk->nama_mata_kuliah,
            'data' => $mk,
        ], 201);
    }

    public function leave(Request $request, int $id)
    {
        if ($request->user()->role !== 'mahasiswa') {
            return response()->json(['message' => 'Hanya mahasiswa yang dapat keluar dari kelas'], 403);
        }

        $request->user()->kelasDiikuti()->detach($id);

        return response()->json([
            'message' => 'Anda telah keluar dari kelas ini',
        ]);
    }

    public function store(Request $request)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Pembuatan kelas dikelola oleh Admin Akademik via Web Admin.',
            ], 403);
        }

        $validated = $request->validate([
            'nama_mata_kuliah' => 'required|string|max:255',
            'kode_mata_kuliah' => 'required|string|max:50|unique:mata_kuliahs,kode_mata_kuliah',
            'deskripsi' => 'nullable|string',
            'sks' => 'nullable|integer|min:1|max:6',
            'hari' => 'nullable|string|max:30',
            'jam' => 'nullable|string|max:50',
            'ruangan' => 'nullable|string|max:100',
            'semester' => 'nullable|integer|min:1|max:14',
        ]);

        $kodeGabung = $this->generateKodeGabung($validated['kode_mata_kuliah']);

        $mataKuliah = MataKuliah::create([
            ...$validated,
            'kode_gabung' => $kodeGabung,
            'sks' => $validated['sks'] ?? 3,
            'hari' => $validated['hari'] ?? 'Senin',
            'jam' => $validated['jam'] ?? '08.00 - 10.00',
            'ruangan' => $validated['ruangan'] ?? 'Ruang A1',
            'semester' => $validated['semester'] ?? 5,
            'dosen_id' => $request->user()->id,
        ]);

        return response()->json([
            'message' => 'Mata kuliah berhasil ditambahkan',
            'data' => $mataKuliah->load('dosen:id,name')->loadCount('mahasiswas'),
        ], 201);
    }

    public function update(Request $request, $id)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Perubahan kelas dikelola oleh Admin Akademik.',
            ], 403);
        }

        $mataKuliah = MataKuliah::where('id', $id)->firstOrFail();

        $validated = $request->validate([
            'nama_mata_kuliah' => 'required|string|max:255',
            'kode_mata_kuliah' => 'required|string|max:50|unique:mata_kuliahs,kode_mata_kuliah,' . $id,
            'deskripsi' => 'nullable|string',
            'sks' => 'nullable|integer|min:1|max:6',
            'hari' => 'nullable|string|max:30',
            'jam' => 'nullable|string|max:50',
            'ruangan' => 'nullable|string|max:100',
            'semester' => 'nullable|integer|min:1|max:14',
        ]);

        $mataKuliah->update($validated);

        return response()->json([
            'message' => 'Mata kuliah berhasil diperbarui',
            'data' => $mataKuliah->fresh('dosen:id,name'),
        ]);
    }

    public function destroy(Request $request, $id)
    {
        if ($request->user()->role !== 'admin') {
            return response()->json([
                'message' => 'Penghapusan kelas dikelola oleh Admin Akademik.',
            ], 403);
        }

        $mataKuliah = MataKuliah::where('id', $id)->firstOrFail();
        $mataKuliah->delete();

        return response()->json([
            'message' => 'Mata kuliah berhasil dihapus',
        ]);
    }

    private function generateKodeGabung(string $kodeMatkul): string
    {
        $prefix = strtoupper(substr(preg_replace('/[^A-Za-z0-9]/', '', $kodeMatkul) ?: 'KLS', 0, 3));
        do {
            $code = $prefix . strtoupper(Str::random(3));
        } while (MataKuliah::where('kode_gabung', $code)->exists());

        return $code;
    }
}
