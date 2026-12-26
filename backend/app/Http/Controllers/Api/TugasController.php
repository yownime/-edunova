<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MataKuliah;
use App\Models\Pengumpulan;
use App\Models\Tugas;
use App\Services\FcmService;
use Illuminate\Http\Request;

class TugasController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $query = Tugas::with(['mataKuliah:id,nama_mata_kuliah,kode_mata_kuliah', 'dosen:id,name'])
            ->withCount('pengumpulans')
            ->latest();

        if ($user->role === 'dosen') {
            $query->where('dosen_id', $user->id);
        } elseif ($user->role === 'mahasiswa') {
            $enrolledIds = $user->kelasDiikuti()->pluck('mata_kuliahs.id');
            $query->whereIn('mata_kuliah_id', $enrolledIds);
        }

        $tugas = $query->get();

        if ($user && $user->role === 'mahasiswa') {
            $submissions = $tugas->isEmpty()
                ? collect()
                : Pengumpulan::where('mahasiswa_id', $user->id)
                    ->whereIn('tugas_id', $tugas->pluck('id'))
                    ->get()
                    ->keyBy('tugas_id');

            $baseUrl = $request->getSchemeAndHttpHost();
            $tugas->transform(function ($item) use ($submissions, $baseUrl) {
                $sub = $submissions->get($item->id);
                if ($sub && !empty($sub->file_tugas) && !str_starts_with($sub->file_tugas, 'http')) {
                    $sub->file_tugas = rtrim($baseUrl, '/') . '/' . ltrim($sub->file_tugas, '/');
                }
                $item->setAttribute('pengumpulan_saya', $sub);
                return $item;
            });
        }

        return response()->json([
            'message' => 'Daftar tugas',
            'data' => $tugas,
        ]);
    }

    public function store(Request $request, FcmService $fcm)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen yang boleh menambahkan tugas',
            ], 403);
        }

        $validated = $request->validate([
            'judul' => 'required|string|max:255',
            'deskripsi' => 'required|string',
            'deadline' => 'required|date',
            'mata_kuliah_id' => 'required|exists:mata_kuliahs,id',
        ]);

        $mk = MataKuliah::with('mahasiswas')->findOrFail($validated['mata_kuliah_id']);
        if ($request->user()->role === 'dosen' && $mk->dosen_id !== $request->user()->id) {
            return response()->json(['message' => 'Anda bukan pengampu mata kuliah ini'], 403);
        }

        $tugas = Tugas::create([
            ...$validated,
            'dosen_id' => $request->user()->id,
            'status' => 'aktif',
        ]);

        $tugas->load(['mataKuliah', 'dosen:id,name']);

        if ($mk->mahasiswas->isNotEmpty()) {
            $fcm->sendToUsers(
                $mk->mahasiswas,
                'Tugas Baru: ' . $tugas->judul,
                $mk->nama_mata_kuliah . ' • Tenggat ' . $tugas->deadline,
                'tugas',
                (string) $tugas->id
            );
        }

        return response()->json([
            'message' => 'Tugas berhasil ditambahkan',
            'data' => $tugas,
        ], 201);
    }

    public function update(Request $request, $id)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen yang boleh mengedit tugas',
            ], 403);
        }

        $tugas = Tugas::find($id);
        if (!$tugas) {
            return response()->json(['message' => 'Tugas tidak ditemukan'], 404);
        }

        if ($request->user()->role === 'dosen' && $tugas->dosen_id != $request->user()->id) {
            return response()->json(['message' => 'Kamu tidak memiliki akses untuk mengedit tugas ini'], 403);
        }

        $validated = $request->validate([
            'judul' => 'required|string|max:255',
            'deskripsi' => 'required|string',
            'deadline' => 'required|date',
            'mata_kuliah_id' => 'required|exists:mata_kuliahs,id',
        ]);

        $tugas->update($validated);

        return response()->json([
            'message' => 'Tugas berhasil diperbarui',
            'data' => $tugas->fresh(['mataKuliah', 'dosen:id,name']),
        ]);
    }

    public function destroy(Request $request, $id)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen yang boleh menghapus tugas',
            ], 403);
        }

        $tugas = Tugas::find($id);
        if (!$tugas) {
            return response()->json(['message' => 'Tugas tidak ditemukan'], 404);
        }

        if ($request->user()->role === 'dosen' && $tugas->dosen_id != $request->user()->id) {
            return response()->json(['message' => 'Kamu tidak memiliki akses untuk menghapus tugas ini'], 403);
        }

        $tugas->delete();

        return response()->json([
            'message' => 'Tugas berhasil dihapus',
        ]);
    }
}
