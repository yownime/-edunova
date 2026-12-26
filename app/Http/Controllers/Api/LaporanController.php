<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Laporan;
use Illuminate\Http\Request;

class LaporanController extends Controller
{
    public function index(Request $request)
    {
        $items = Laporan::where('user_id', $request->user()->id)
            ->latest()
            ->get();

        return response()->json([
            'message' => 'Riwayat laporan & pesan ke admin',
            'data' => $items,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'judul' => 'required|string|max:255',
            'kategori' => 'nullable|string|max:50',
            'pesan' => 'required|string',
        ]);

        $laporan = Laporan::create([
            'user_id' => $request->user()->id,
            'judul' => $validated['judul'],
            'kategori' => $validated['kategori'] ?? 'kendala',
            'pesan' => $validated['pesan'],
            'status' => 'baru',
        ]);

        return response()->json([
            'message' => 'Laporan berhasil dikirim ke Admin.',
            'data' => $laporan,
        ], 201);
    }
}
