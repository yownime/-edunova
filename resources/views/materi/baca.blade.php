<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ $materi->judul }} — EduNova</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Cinzel:wght@600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Plus Jakarta Sans', sans-serif; background: #F4F7FD; }
        .font-display { font-family: 'Cinzel', serif; }
        @media print {
            .no-print { display: none !important; }
            body { background: #ffffff; }
            .paper { box-shadow: none !important; border: none !important; }
        }
    </style>
</head>
<body class="min-h-screen text-slate-800 py-8 px-4">
    <div class="max-w-3xl mx-auto">
        <div class="no-print flex flex-wrap items-center justify-between gap-3 mb-6">
            <a href="{{ url('/') }}" class="inline-flex items-center gap-2 text-sm font-semibold text-[#203A82] hover:underline">
                <span>←</span> Kembali ke Beranda EduNova
            </a>
            <button onclick="window.print()" class="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-[#203A82] hover:bg-[#192F6A] text-white text-sm font-semibold shadow-sm transition">
                <span>🖨️</span> Cetak / Simpan PDF
            </button>
        </div>

        <article class="paper bg-white rounded-3xl shadow-sm border border-slate-200/80 overflow-hidden">
            <header class="bg-gradient-to-br from-[#203A82] to-[#3459BE] text-white p-7 md:p-9">
                <div class="flex flex-wrap items-center gap-2 text-xs font-semibold uppercase tracking-wider text-blue-100 mb-3">
                    <span class="px-2.5 py-1 rounded-full bg-white/15">
                        {{ $materi->mataKuliah->kode_mata_kuliah ?? 'EDUNOVA' }}
                    </span>
                    <span class="px-2.5 py-1 rounded-full bg-white/15">
                        Pertemuan {{ $materi->pertemuan ?? 1 }}
                    </span>
                    @if(!empty($materi->mataKuliah->kode_gabung))
                        <span class="px-2.5 py-1 rounded-full bg-white/15">
                            Kode Kelas: {{ $materi->mataKuliah->kode_gabung }}
                        </span>
                    @endif
                </div>
                <h1 class="text-2xl md:text-3xl font-bold leading-snug mb-2">{{ $materi->judul }}</h1>
                <p class="text-sm text-blue-100">
                    Mata Kuliah: <strong class="text-white">{{ $materi->mataKuliah->nama_mata_kuliah ?? '-' }}</strong>
                    @if($materi->mataKuliah?->dosen)
                        • Dosen: <strong class="text-white">{{ $materi->mataKuliah->dosen->name }}</strong>
                    @endif
                </p>
            </header>

            <div class="p-7 md:p-9 space-y-6">
                @if(!empty($materi->file_path))
                    <div class="no-print p-4 rounded-2xl bg-blue-50 border border-blue-200 flex flex-wrap items-center justify-between gap-3">
                        <div>
                            <p class="text-xs font-semibold uppercase tracking-wide text-[#203A82]">Lampiran File Materi</p>
                            <p class="text-sm text-slate-600">Dosen melampirkan dokumen pendukung untuk materi ini.</p>
                        </div>
                        <a href="{{ $materi->file_path }}" target="_blank" class="px-4 py-2 rounded-xl bg-[#203A82] text-white text-sm font-semibold hover:bg-[#192F6A] transition">
                            Unduh Lampiran
                        </a>
                    </div>
                @endif

                <section>
                    <h2 class="text-sm font-bold uppercase tracking-wider text-slate-400 mb-3">Ringkasan & Isi Materi</h2>
                    <div class="prose max-w-none text-slate-700 leading-relaxed whitespace-pre-line text-[15px]">{{ $materi->deskripsi ?: 'Materi pembelajaran telah disiapkan oleh dosen pengampu mata kuliah ini. Gunakan tombol Cetak / Simpan PDF di atas apabila ingin menyimpan salinan ringkasan materi untuk dipelajari secara luring.' }}</div>
                </section>

                <footer class="pt-6 border-t border-slate-100 flex flex-wrap items-center justify-between gap-2 text-xs text-slate-400">
                    <span>Diperbarui {{ $materi->updated_at?->format('d M Y, H:i') }}</span>
                    <span class="font-display text-[#203A82] font-semibold">EDUNOVA E-LEARNING</span>
                </footer>
            </div>
        </article>
    </div>
</body>
</html>
