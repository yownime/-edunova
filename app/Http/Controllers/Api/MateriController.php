<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FileUpload;
use App\Models\MataKuliah;
use App\Models\Materi;
use App\Services\FcmService;
use Illuminate\Http\Request;

class MateriController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $query = Materi::with(['mataKuliah:id,nama_mata_kuliah,kode_mata_kuliah', 'dosen:id,name'])
            ->latest();

        if ($user->role === 'dosen') {
            $query->where('dosen_id', $user->id);
        } elseif ($user->role === 'mahasiswa') {
            $enrolledIds = $user->kelasDiikuti()->pluck('mata_kuliahs.id');
            $query->whereIn('mata_kuliah_id', $enrolledIds);
        }

        if ($request->filled('mata_kuliah_id')) {
            $query->where('mata_kuliah_id', $request->query('mata_kuliah_id'));
        }

        $baseUrl = $request->getSchemeAndHttpHost();
        $materis = $query->get()->map(function ($m) use ($baseUrl) {
            $resolved = $this->resolveDownloadUrl($m, $baseUrl);
            $m->setAttribute('download_url', $resolved);
            return $m;
        });

        return response()->json([
            'message' => 'Daftar materi',
            'data' => $materis,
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

        $mk = MataKuliah::with('mahasiswas')->findOrFail($validated['mata_kuliah_id']);
        if ($request->user()->role === 'dosen' && $mk->dosen_id !== $request->user()->id) {
            return response()->json(['message' => 'Anda bukan pengampu mata kuliah ini'], 403);
        }

        $fileUrl = null;
        if ($request->hasFile('file')) {
            $uploaded = $request->file('file');
            $raw = file_get_contents($uploaded->getRealPath());
            $fileRecord = FileUpload::create([
                'user_id' => $request->user()->id,
                'original_name' => $uploaded->getClientOriginalName(),
                'mime_type' => $uploaded->getMimeType() ?: 'application/octet-stream',
                'size' => $uploaded->getSize() ?: strlen($raw),
                'content_b64' => base64_encode($raw),
            ]);
            $safeName = rawurlencode($uploaded->getClientOriginalName());
            $fileUrl = '/files/' . $fileRecord->id . '/' . $safeName;
        }

        $cleanLink = !empty($validated['link_url']) && !str_contains($validated['link_url'], 'edunova.ac.id')
            ? $validated['link_url']
            : null;

        $materi = Materi::create([
            'mata_kuliah_id' => $validated['mata_kuliah_id'],
            'dosen_id' => $request->user()->id,
            'judul' => $validated['judul'],
            'deskripsi' => $validated['deskripsi'] ?? null,
            'pertemuan' => $validated['pertemuan'] ?? 1,
            'file_path' => $fileUrl,
            'link_url' => $cleanLink,
        ]);

        $materi->load(['mataKuliah', 'dosen:id,name']);
        $materi->setAttribute('download_url', $this->resolveDownloadUrl($materi, $request->getSchemeAndHttpHost()));

        if ($mk->mahasiswas->isNotEmpty()) {
            $fcm->sendToUsers(
                $mk->mahasiswas,
                'Materi Baru: ' . $mk->nama_mata_kuliah,
                $materi->judul,
                'materi',
                (string) $materi->id
            );
        }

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

    private function resolveDownloadUrl(Materi $m, string $baseUrl): string
    {
        if (!empty($m->file_path)) {
            return str_starts_with($m->file_path, 'http')
                ? $m->file_path
                : rtrim($baseUrl, '/') . '/' . ltrim($m->file_path, '/');
        }

        if (!empty($m->link_url) && !str_contains($m->link_url, 'edunova.ac.id')) {
            return $m->link_url;
        }

        return rtrim($baseUrl, '/') . '/materi/' . $m->id . '/baca';
    }
}
