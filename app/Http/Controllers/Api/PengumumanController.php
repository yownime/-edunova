<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MataKuliah;
use App\Models\Pengumuman;
use App\Services\FcmService;
use Illuminate\Http\Request;

class PengumumanController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $role = $user?->role ?? 'semua';
        $mataKuliahId = $request->query('mata_kuliah_id');

        $query = Pengumuman::with([
            'user:id,name,role',
            'mataKuliah:id,nama_mata_kuliah,kode_mata_kuliah',
        ])->latest();

        if (!empty($mataKuliahId)) {
            $query->where('mata_kuliah_id', (int) $mataKuliahId);
        } elseif ($role === 'mahasiswa') {
            $enrolledIds = $user->kelasDiikuti()->pluck('mata_kuliahs.id');
            $query->where(function ($q) use ($enrolledIds) {
                $q->where(function ($g) {
                    $g->whereNull('mata_kuliah_id')
                        ->whereIn('target_role', ['semua', 'mahasiswa']);
                });
                if ($enrolledIds->isNotEmpty()) {
                    $q->orWhereIn('mata_kuliah_id', $enrolledIds);
                }
            });
        } elseif ($role === 'dosen') {
            $myCourseIds = MataKuliah::where('dosen_id', $user->id)->pluck('id');
            $query->where(function ($q) use ($user, $myCourseIds) {
                $q->where('user_id', $user->id)
                    ->orWhere(function ($g) {
                        $g->whereNull('mata_kuliah_id')
                            ->whereIn('target_role', ['semua', 'dosen']);
                    });
                if ($myCourseIds->isNotEmpty()) {
                    $q->orWhereIn('mata_kuliah_id', $myCourseIds);
                }
            });
        }

        return response()->json([
            'message' => 'Daftar pengumuman',
            'data' => $query->get(),
        ]);
    }

    public function store(Request $request, FcmService $fcm)
    {
        $user = $request->user();
        if (!in_array($user->role, ['dosen', 'admin'], true)) {
            return response()->json(['message' => 'Hanya dosen atau admin yang boleh membuat pengumuman'], 403);
        }

        $validated = $request->validate([
            'mata_kuliah_id' => $user->role === 'dosen'
                ? 'required|exists:mata_kuliahs,id'
                : 'nullable|exists:mata_kuliahs,id',
            'judul' => 'required|string|max:255',
            'isi' => 'required|string',
            'kategori' => 'nullable|in:akademik,kampus,umum',
            'target_role' => 'nullable|in:semua,mahasiswa,dosen',
        ]);

        $mk = null;
        if (!empty($validated['mata_kuliah_id'])) {
            $mk = MataKuliah::with('mahasiswas')->findOrFail($validated['mata_kuliah_id']);
            if ($user->role === 'dosen' && $mk->dosen_id !== $user->id) {
                return response()->json(['message' => 'Anda bukan pengampu mata kuliah ini'], 403);
            }
        }

        $targetRole = $mk ? 'mahasiswa' : ($validated['target_role'] ?? 'mahasiswa');

        $pengumuman = Pengumuman::create([
            'user_id' => $user->id,
            'mata_kuliah_id' => $mk?->id,
            'judul' => $validated['judul'],
            'isi' => $validated['isi'],
            'kategori' => $validated['kategori'] ?? 'akademik',
            'target_role' => $targetRole,
        ]);

        if ($mk) {
            if ($mk->mahasiswas->isNotEmpty()) {
                $fcm->sendToUsers(
                    $mk->mahasiswas,
                    'Pengumuman [' . $mk->kode_mata_kuliah . ']: ' . $pengumuman->judul,
                    mb_strimwidth($pengumuman->isi, 0, 120, '...'),
                    'pengumuman',
                    (string) $pengumuman->id
                );
            }
        } else {
            $fcm->broadcastByRole(
                $targetRole,
                'Pengumuman: ' . $pengumuman->judul,
                mb_strimwidth($pengumuman->isi, 0, 120, '...'),
                'pengumuman',
                (string) $pengumuman->id
            );
        }

        return response()->json([
            'message' => 'Pengumuman berhasil dipublikasikan',
            'data' => $pengumuman->load(['user:id,name,role', 'mataKuliah:id,nama_mata_kuliah,kode_mata_kuliah']),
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
