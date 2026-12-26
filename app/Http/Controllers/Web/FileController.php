<?php

namespace App\Http\Controllers\Web;

use App\Http\Controllers\Controller;
use App\Models\FileUpload;
use App\Models\Materi;

class FileController extends Controller
{
    public function serve(int $id, ?string $name = null)
    {
        $file = FileUpload::findOrFail($id);
        $binary = base64_decode($file->content_b64, true);

        if ($binary === false) {
            abort(404, 'File tidak dapat dibaca.');
        }

        $safeName = str_replace(['"', '\\', '/'], '_', $file->original_name);

        return response($binary, 200, [
            'Content-Type' => $file->mime_type ?: 'application/octet-stream',
            'Content-Length' => (string) strlen($binary),
            'Content-Disposition' => 'inline; filename="' . $safeName . '"',
            'Cache-Control' => 'public, max-age=86400',
        ]);
    }

    public function bacaMateri(int $id)
    {
        $materi = Materi::with(['mataKuliah', 'dosen:id,name'])->findOrFail($id);

        if (!empty($materi->file_path)) {
            return redirect($materi->file_path);
        }

        if (!empty($materi->link_url) && !str_contains($materi->link_url, 'edunova.ac.id')) {
            return redirect()->away($materi->link_url);
        }

        return view('materi.baca', compact('materi'));
    }
}
