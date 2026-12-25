<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Pengumuman;
use App\Services\FcmService;
use Illuminate\Http\Request;

class PengumumanController extends Controller
{
    public function index(Request $request)
    {
        $role = $request->user()?->role ?? 'semua';

        $query = Pengumuman::with('user:id,name,role')->latest();
        if (in_array($role, ['mahasiswa', 'dosen'], true)) {
            $query->whereIn('target_role', ['semua', $role]);
        }

        return response()->json([
            'message' => 'Daftar pengumuman',
            'data' => $query->get(),
        ]);
    }

    public function store(Request $request, FcmService $fcm)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json(['message' => 'Hanya dosen atau admin yang boleh membuat pengumuman'], 403);
        }

        $validated = $request->validate([
            'judul' => 'required|string|max:255',
            'isi' => 'required|string',
            'kategori' => 'nullable|in:akademik,kampus,umum',
            'target_role' => 'nullable|in:semua,mahasiswa,dosen',
        ]);

        $targetRole = $validated['target_role'] ?? 'mahasiswa';

        $pengumuman = Pengumuman::create([
            'user_id' => $request->user()->id,
            'judul' => $validated['judul'],
            'isi' => $validated['isi'],
            'kategori' => $validated['kategori'] ?? 'akademik',
            'target_role' => $targetRole,
        ]);

        $fcm->broadcastByRole(
            $targetRole,
            'Pengumuman: ' . $pengumuman->judul,
            mb_strimwidth($pengumuman->isi, 0, 120, '...'),
            'pengumuman',
            (string) $pengumuman->id
        );

        return response()->json([
            'message' => 'Pengumuman berhasil dipublikasikan',
            'data' => $pengumuman->load('user:id,name,role'),
        ], 201);
    }

    public function destroy(Request $request, $id)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json(['message' => 'Akses ditolak'], 403);
        }

        $pengumuman = Pengumuman::findOrFail($id);
        if ($request->user()->role === 'dosen' && $pengumuman->user_id !== $request->user()->id) {
            return response()->json(['message' => 'Bukan pengumuman Anda'], 403);
        }

        $pengumuman->delete();

        return response()->json(['message' => 'Pengumuman dihapus']);
    }
}
