<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Materi;
use App\Services\FcmService;
use Illuminate\Http\Request;

class MateriController extends Controller
{
    public function index(Request $request)
    {
        $query = Materi::with(['mataKuliah:id,nama_mata_kuliah,kode_mata_kuliah', 'dosen:id,name'])
            ->latest();

        if ($request->filled('mata_kuliah_id')) {
            $query->where('mata_kuliah_id', $request->query('mata_kuliah_id'));
        }

        return response()->json([
            'message' => 'Daftar materi',
            'data' => $query->get(),
        ]);
    }

    public function store(Request $request, FcmService $fcm)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen yang boleh menambah materi',
            ], 403);
        }

        $validated = $request->validate([
            'mata_kuliah_id' => 'required|exists:mata_kuliahs,id',
            'judul' => 'required|string|max:255',
            'deskripsi' => 'nullable|string',
            'pertemuan' => 'nullable|integer|min:1|max:32',
            'link_url' => 'nullable|string|max:500',
            'file' => 'nullable|file|max:10240',
        ]);

        $filePath = null;
        if ($request->hasFile('file')) {
            $filePath = $request->file('file')->store('materi', 'public');
        }

        $materi = Materi::create([
            'mata_kuliah_id' => $validated['mata_kuliah_id'],
            'dosen_id' => $request->user()->id,
            'judul' => $validated['judul'],
            'deskripsi' => $validated['deskripsi'] ?? null,
            'pertemuan' => $validated['pertemuan'] ?? 1,
            'file_path' => $filePath ? asset('storage/' . $filePath) : null,
            'link_url' => $validated['link_url'] ?? null,
        ]);

        $materi->load(['mataKuliah', 'dosen:id,name']);

        $fcm->broadcastByRole(
            'mahasiswa',
            'Materi Baru: ' . ($materi->mataKuliah->nama_mata_kuliah ?? 'Kuliah'),
            $materi->judul,
            'materi',
            (string) $materi->id
        );

        return response()->json([
            'message' => 'Materi berhasil ditambahkan',
            'data' => $materi,
        ], 201);
    }

    public function destroy(Request $request, $id)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json(['message' => 'Akses ditolak'], 403);
        }

        $materi = Materi::findOrFail($id);
        if ($request->user()->role === 'dosen' && $materi->dosen_id !== $request->user()->id) {
            return response()->json(['message' => 'Bukan materi Anda'], 403);
        }

        $materi->delete();

        return response()->json(['message' => 'Materi berhasil dihapus']);
    }
}
