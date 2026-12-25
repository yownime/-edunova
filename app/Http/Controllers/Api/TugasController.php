<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Tugas;
use App\Services\FcmService;
use Illuminate\Http\Request;

class TugasController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $tugas = Tugas::with(['mataKuliah:id,nama_mata_kuliah,kode_mata_kuliah', 'dosen:id,name'])
            ->withCount('pengumpulans')
            ->latest()
            ->get();

        if ($user && $user->role === 'mahasiswa') {
            $submissions = $tugas->isEmpty()
                ? collect()
                : \App\Models\Pengumpulan::where('mahasiswa_id', $user->id)
                    ->whereIn('tugas_id', $tugas->pluck('id'))
                    ->get()
                    ->keyBy('tugas_id');

            $tugas->transform(function ($item) use ($submissions) {
                $item->setAttribute('pengumpulan_saya', $submissions->get($item->id));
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

        $tugas = Tugas::create([
            ...$validated,
            'dosen_id' => $request->user()->id,
            'status' => 'aktif',
        ]);

        $tugas->load(['mataKuliah', 'dosen:id,name']);

        $fcm->broadcastByRole(
            'mahasiswa',
            'Tugas Baru: ' . $tugas->judul,
            ($tugas->mataKuliah->nama_mata_kuliah ?? 'Mata Kuliah') . ' • Tenggat ' . $tugas->deadline,
            'tugas',
            (string) $tugas->id
        );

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
