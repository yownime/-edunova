<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\FileUpload;
use App\Models\Pengumpulan;
use App\Models\Tugas;
use App\Services\FcmService;
use Illuminate\Http\Request;

class PengumpulanController extends Controller
{
    public function store(Request $request, FcmService $fcm)
    {
        if ($request->user()->role !== 'mahasiswa') {
            return response()->json([
                'message' => 'Hanya mahasiswa yang boleh mengumpulkan tugas',
            ], 403);
        }

        $validated = $request->validate([
            'tugas_id' => 'required|exists:tugas,id',
            'jawaban' => 'nullable|string',
            'file' => 'nullable|file|max:10240',
        ]);

        $tugas = Tugas::with('dosen')->findOrFail($validated['tugas_id']);
        $enrolled = $request->user()->kelasDiikuti()->where('mata_kuliah_id', $tugas->mata_kuliah_id)->exists();
        if (!$enrolled) {
            return response()->json([
                'message' => 'Anda belum bergabung di mata kuliah untuk tugas ini.',
            ], 403);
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

        $existingFile = Pengumpulan::where('tugas_id', $validated['tugas_id'])
            ->where('mahasiswa_id', $request->user()->id)
            ->value('file_tugas');

        $pengumpulan = Pengumpulan::updateOrCreate(
            [
                'tugas_id' => $validated['tugas_id'],
                'mahasiswa_id' => $request->user()->id,
            ],
            [
                'jawaban' => $validated['jawaban'] ?? null,
                'file_tugas' => $fileUrl ?? $existingFile,
                'status' => 'terkirim',
            ]
        );

        if ($tugas->dosen) {
            $fcm->sendToUser(
                $tugas->dosen,
                'Pengumpulan Tugas Baru',
                $request->user()->name . ' mengumpulkan ' . $tugas->judul,
                'tugas',
                (string) $pengumpulan->id
            );
        }

        $pengumpulan->load('tugas');
        if (!empty($pengumpulan->file_tugas) && !str_starts_with($pengumpulan->file_tugas, 'http')) {
            $pengumpulan->file_tugas = rtrim($request->getSchemeAndHttpHost(), '/') . '/' . ltrim($pengumpulan->file_tugas, '/');
        }

        return response()->json([
            'message' => 'Tugas berhasil dikumpulkan',
            'data' => $pengumpulan,
        ], 201);
    }

    public function index(Request $request)
    {
        if ($request->user()->role !== 'mahasiswa') {
            return response()->json([
                'message' => 'Fitur ini khusus untuk mahasiswa',
            ], 403);
        }

        $baseUrl = $request->getSchemeAndHttpHost();
        $pengumpulan = Pengumpulan::with(['tugas.mataKuliah'])
            ->where('mahasiswa_id', $request->user()->id)
            ->latest()
            ->get()
            ->map(function ($p) use ($baseUrl) {
                $p->file_tugas = $this->normalizeFileUrl($p->file_tugas, $baseUrl);
                return $p;
            });

        return response()->json([
            'message' => 'Daftar tugas dan nilai mahasiswa',
            'data' => $pengumpulan,
        ]);
    }

    public function dosenIndex(Request $request)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen yang boleh melihat semua pengumpulan',
            ], 403);
        }

        $query = Pengumpulan::with([
            'tugas.mataKuliah',
            'mahasiswa:id,name,email,nim_nidn',
        ])->latest();

        if ($request->user()->role === 'dosen') {
            $query->whereHas('tugas', function ($q) use ($request) {
                $q->where('dosen_id', $request->user()->id);
            });
        }

        $baseUrl = $request->getSchemeAndHttpHost();
        $list = $query->get()->map(function ($p) use ($baseUrl) {
            $p->file_tugas = $this->normalizeFileUrl($p->file_tugas, $baseUrl);
            return $p;
        });

        return response()->json([
            'message' => 'Daftar pengumpulan mahasiswa',
            'data' => $list,
        ]);
    }

    public function beriNilai(Request $request, $id, FcmService $fcm)
    {
        if (!in_array($request->user()->role, ['dosen', 'admin'], true)) {
            return response()->json([
                'message' => 'Hanya dosen yang boleh memberikan nilai',
            ], 403);
        }

        $validated = $request->validate([
            'nilai' => 'required|numeric|min:0|max:100',
            'feedback' => 'nullable|string',
        ]);

        $pengumpulan = Pengumpulan::with(['tugas.mataKuliah', 'mahasiswa'])->findOrFail($id);

        if ($request->user()->role === 'dosen' && $pengumpulan->tugas->dosen_id !== $request->user()->id) {
            return response()->json([
                'message' => 'Kamu tidak berhak menilai pengumpulan ini',
            ], 403);
        }

        $pengumpulan->update([
            'nilai' => $validated['nilai'],
            'feedback' => $validated['feedback'] ?? null,
            'status' => 'dinilai',
        ]);

        if ($pengumpulan->mahasiswa) {
            $fcm->sendToUser(
                $pengumpulan->mahasiswa,
                'Nilai Baru Diumumkan',
                ($pengumpulan->tugas->judul ?? 'Tugas') . ' • Nilai: ' . $validated['nilai'],
                'nilai',
                (string) $pengumpulan->id
            );
        }

        return response()->json([
            'message' => 'Nilai berhasil diberikan',
            'data' => $pengumpulan->fresh(['tugas.mataKuliah', 'mahasiswa:id,name,email,nim_nidn']),
        ]);
    }

    public function rekapNilai(Request $request)
    {
        $user = $request->user();
        $courses = $user->kelasDiikuti()->with('dosen:id,name')->get();
        $submissions = Pengumpulan::with('tugas')
            ->where('mahasiswa_id', $user->id)
            ->get();

        $totalSks = $courses->sum('sks');
        $bobotSum = 0.0;
        $sksDinilai = 0;

        $courseGrades = $courses->map(function ($mk) use ($submissions, &$bobotSum, &$sksDinilai) {
            $mkSubs = $submissions->filter(fn ($s) => $s->tugas && $s->tugas->mata_kuliah_id === $mk->id && $s->nilai !== null);
            $avg = $mkSubs->isNotEmpty() ? round((float) $mkSubs->avg('nilai'), 1) : null;
            [$letter, $point] = $this->toLetterAndPoint($avg);

            if ($avg !== null) {
                $bobotSum += $point * $mk->sks;
                $sksDinilai += $mk->sks;
            }

            return [
                'mata_kuliah_id' => $mk->id,
                'kode_mata_kuliah' => $mk->kode_mata_kuliah,
                'nama_mata_kuliah' => $mk->nama_mata_kuliah,
                'sks' => $mk->sks,
                'semester' => $mk->semester,
                'rata_rata' => $avg,
                'nilai_huruf' => $letter,
                'jumlah_tugas_dinilai' => $mkSubs->count(),
            ];
        });

        $ipk = $sksDinilai > 0 ? round($bobotSum / $sksDinilai, 2) : 0.0;

        return response()->json([
            'message' => 'Rekap nilai mahasiswa',
            'data' => [
                'ipk' => $ipk,
                'total_sks' => $totalSks,
                'mata_kuliah' => $courseGrades,
            ],
        ]);
    }

    private function normalizeFileUrl(?string $url, string $baseUrl): ?string
    {
        if (empty($url)) {
            return null;
        }
        if (preg_match('#^https?://(localhost|127\.0\.0\.1|10\.0\.2\.2)(:\d+)?(/.*)$#', $url, $m)) {
            return rtrim($baseUrl, '/') . $m[3];
        }
        if (str_starts_with($url, 'http')) {
            return $url;
        }
        return rtrim($baseUrl, '/') . '/' . ltrim($url, '/');
    }

    private function toLetterAndPoint(?float $score): array
    {
        if ($score === null) {
            return ['-', 0.0];
        }
        if ($score >= 85) {
            return ['A', 4.0];
        }
        if ($score >= 80) {
            return ['A-', 3.7];
        }
        if ($score >= 75) {
            return ['B+', 3.3];
        }
        if ($score >= 70) {
            return ['B', 3.0];
        }
        if ($score >= 65) {
            return ['C+', 2.5];
        }
        if ($score >= 60) {
            return ['C', 2.0];
        }
        return ['D', 1.0];
    }
}
