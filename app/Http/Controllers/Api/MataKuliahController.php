<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\MataKuliah;
use Illuminate\Http\Request;

class MataKuliahController extends Controller
{
    public function index()
    {
        $courses = MataKuliah::with('dosen:id,name,nim_nidn')
            ->withCount(['materis', 'tugas', 'absensis'])
            ->orderBy('hari')
            ->orderBy('jam')
            ->get();

        return response()->json([
            'message' => 'Daftar mata kuliah',
            'data' => $courses,
        ]);
    }

    public function jadwal(Request $request)
    {
        $hari = $request->query('hari');

        $query = MataKuliah::with('dosen:id,name')
            ->orderBy('jam');

        if (!empty($hari)) {
            $query->where('hari', $hari);
        }

        return response()->json([
            'message' => 'Jadwal perkuliahan',
            'data' => $query->get(),
        ]);
    }

    public function store(Request $request)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen atau admin yang boleh menambahkan mata kuliah',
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

        $mataKuliah = MataKuliah::create([
            ...$validated,
            'sks' => $validated['sks'] ?? 3,
            'hari' => $validated['hari'] ?? 'Senin',
            'jam' => $validated['jam'] ?? '08.00 - 10.00',
            'ruangan' => $validated['ruangan'] ?? 'Ruang A1',
            'semester' => $validated['semester'] ?? 5,
            'dosen_id' => $request->user()->id,
        ]);

        return response()->json([
            'message' => 'Mata kuliah berhasil ditambahkan',
            'data' => $mataKuliah->load('dosen:id,name'),
        ], 201);
    }

    public function update(Request $request, $id)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen yang boleh mengedit mata kuliah',
            ], 403);
        }

        $query = MataKuliah::where('id', $id);
        if ($request->user()->role === 'dosen') {
            $query->where('dosen_id', $request->user()->id);
        }
        $mataKuliah = $query->firstOrFail();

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
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen yang boleh menghapus mata kuliah',
            ], 403);
        }

        $query = MataKuliah::where('id', $id);
        if ($request->user()->role === 'dosen') {
            $query->where('dosen_id', $request->user()->id);
        }
        $mataKuliah = $query->firstOrFail();
        $mataKuliah->delete();

        return response()->json([
            'message' => 'Mata kuliah berhasil dihapus',
        ]);
    }
}
