@extends('admin.layout')
@section('title', 'Akademik & Penilaian - Edunova Admin')

@section('content')
<div class="mb-6">
    <h2 class="text-2xl font-extrabold text-slate-900">Manajemen Akademik & Nilai</h2>
    <p class="text-sm text-slate-500">Kelola Mata Kuliah, Tugas, Pengumpulan & Nilai Mahasiswa, serta Pengumuman.</p>
</div>

<div class="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
    <!-- Tambah Mata Kuliah -->
    <div class="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm">
        <h3 class="font-bold text-slate-900 mb-4">Tambah Mata Kuliah</h3>
        <form method="POST" action="{{ route('admin.matkul.store') }}" class="grid grid-cols-2 gap-3">
            @csrf
            <input type="text" name="kode_mata_kuliah" placeholder="Kode (SI505)" required class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
            <input type="text" name="nama_mata_kuliah" placeholder="Nama Mata Kuliah" required class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
            <select name="dosen_id" class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
                @foreach($dosens as $d)
                    <option value="{{ $d->id }}">{{ $d->name }}</option>
                @endforeach
            </select>
            <input type="number" name="sks" value="3" min="1" max="6" placeholder="SKS" required class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
            <input type="text" name="hari" value="Senin" placeholder="Hari" required class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
            <input type="text" name="jam" value="08.00 - 10.00" placeholder="Jam" required class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
            <input type="text" name="ruangan" value="Ruang A1" placeholder="Ruangan" required class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
            <select name="semester" required class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
                @for($s = 1; $s <= 8; $s++)
                    <option value="{{ $s }}" @selected($s === 5)>Semester {{ $s }}</option>
                @endfor
            </select>
            <textarea name="deskripsi" placeholder="Deskripsi mata kuliah" class="col-span-2 px-3 py-2 rounded-xl border border-slate-200 text-sm"></textarea>
            <button type="submit" class="col-span-2 py-2.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white font-bold text-sm">Simpan Mata Kuliah</button>
        </form>
    </div>

    <!-- Buat Pengumuman -->
    <div class="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm">
        <h3 class="font-bold text-slate-900 mb-4">Publikasikan Pengumuman (Auto Push Notif)</h3>
        <form method="POST" action="{{ route('admin.pengumuman.store') }}" class="space-y-3">
            @csrf
            <input type="text" name="judul" placeholder="Judul Pengumuman" required class="w-full px-3 py-2 rounded-xl border border-slate-200 text-sm">
            <div class="grid grid-cols-2 gap-3">
                <select name="kategori" class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
                    <option value="kampus">Kampus</option>
                    <option value="akademik">Akademik</option>
                    <option value="umum">Umum</option>
                </select>
                <select name="target_role" class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
                    <option value="semua">Semua (Dosen & Mhs)</option>
                    <option value="mahasiswa">Mahasiswa Saja</option>
                    <option value="dosen">Dosen Saja</option>
                </select>
            </div>
            <textarea name="isi" rows="4" placeholder="Isi pengumuman..." required class="w-full px-3 py-2 rounded-xl border border-slate-200 text-sm"></textarea>
            <button type="submit" class="w-full py-2.5 rounded-xl bg-indigo-600 hover:bg-indigo-700 text-white font-bold text-sm">Kirim Pengumuman</button>
        </form>
    </div>
</div>

<!-- Tabel Mata Kuliah -->
<div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6 mb-8">
    <h3 class="font-bold text-slate-900 mb-4">Daftar Mata Kuliah ({{ $mataKuliahs->count() }})</h3>
    <div class="overflow-x-auto">
        <table class="w-full text-sm text-left">
            <thead class="bg-slate-50 text-xs uppercase text-slate-500">
                <tr>
                    <th class="px-4 py-2.5">Kode & Nama</th>
                    <th class="px-4 py-2.5">Semester & Kode</th>
                    <th class="px-4 py-2.5">Dosen Pengampu</th>
                    <th class="px-4 py-2.5">Jadwal & SKS</th>
                    <th class="px-4 py-2.5">Materi / Tugas / Mhs</th>
                    <th class="px-4 py-2.5 text-right">Aksi</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
                @foreach($mataKuliahs as $mk)
                    <tr>
                        <td class="px-4 py-3 font-bold">{{ $mk->kode_mata_kuliah }} — {{ $mk->nama_mata_kuliah }}</td>
                        <td class="px-4 py-3">
                            <span class="px-2.5 py-1 rounded-lg bg-indigo-50 text-indigo-700 text-xs font-bold">Smt {{ $mk->semester ?? 5 }}</span>
                            <span class="ml-1 px-2 py-1 rounded-lg bg-blue-50 text-blue-700 font-mono text-xs font-bold">{{ $mk->kode_gabung ?? '-' }}</span>
                        </td>
                        <td class="px-4 py-3 text-slate-600">
                            <form method="POST" action="{{ route('admin.matkul.assign', $mk->id) }}" class="flex items-center gap-1.5">
                                @csrf
                                <select name="dosen_id" class="px-2 py-1 rounded-lg border border-slate-200 text-xs max-w-[160px]">
                                    @foreach($dosens as $d)
                                        <option value="{{ $d->id }}" @selected($mk->dosen_id === $d->id)>{{ $d->name }}</option>
                                    @endforeach
                                </select>
                                <button type="submit" class="px-2.5 py-1 rounded-lg bg-slate-800 hover:bg-slate-900 text-white text-xs font-semibold">Simpan</button>
                            </form>
                        </td>
                        <td class="px-4 py-3 text-xs text-slate-500">{{ $mk->hari }}, {{ $mk->jam }} • {{ $mk->ruangan }} ({{ $mk->sks }} SKS)</td>
                        <td class="px-4 py-3 text-xs">{{ $mk->materis_count }} Materi • {{ $mk->tugas_count }} Tugas • {{ $mk->mahasiswas_count ?? 0 }} Mhs</td>
                        <td class="px-4 py-3 text-right">
                            <form method="POST" action="{{ route('admin.matkul.delete', $mk->id) }}" onsubmit="return confirm('Hapus mata kuliah ini?')">
                                @csrf @method('DELETE')
                                <button type="submit" class="text-xs font-bold text-rose-600 hover:underline">Hapus</button>
                            </form>
                        </td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>

<!-- Pengumpulan Tugas & Beri Nilai -->
<div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
    <h3 class="font-bold text-slate-900 mb-4">Pengumpulan Tugas Mahasiswa ({{ $pengumpulans->count() }})</h3>
    <div class="overflow-x-auto">
        <table class="w-full text-sm text-left">
            <thead class="bg-slate-50 text-xs uppercase text-slate-500">
                <tr>
                    <th class="px-4 py-2.5">Mahasiswa</th>
                    <th class="px-4 py-2.5">Tugas</th>
                    <th class="px-4 py-2.5">Jawaban / File</th>
                    <th class="px-4 py-2.5">Nilai & Feedback</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
                @foreach($pengumpulans as $sub)
                    <tr>
                        <td class="px-4 py-3">
                            <p class="font-bold">{{ $sub->mahasiswa->name ?? '-' }}</p>
                            <p class="text-xs text-slate-500">{{ $sub->mahasiswa->nim_nidn ?? '-' }}</p>
                        </td>
                        <td class="px-4 py-3">
                            <p class="font-semibold">{{ $sub->tugas->judul ?? '-' }}</p>
                            <p class="text-xs text-slate-500">{{ $sub->tugas->mataKuliah->nama_mata_kuliah ?? '-' }}</p>
                        </td>
                        <td class="px-4 py-3 text-xs text-slate-600 max-w-xs">
                            <p>{{ $sub->jawaban ?? '-' }}</p>
                            @if($sub->file_tugas)
                                <a href="{{ $sub->file_tugas }}" target="_blank" class="text-blue-600 font-bold underline">Lihat File</a>
                            @endif
                        </td>
                        <td class="px-4 py-3">
                            <form method="POST" action="{{ route('admin.nilai.store', $sub->id) }}" class="flex items-center gap-2">
                                @csrf
                                <input type="number" name="nilai" value="{{ $sub->nilai }}" min="0" max="100" step="0.5" placeholder="0-100" required class="w-20 px-2 py-1.5 rounded-lg border border-slate-200 text-xs">
                                <input type="text" name="feedback" value="{{ $sub->feedback }}" placeholder="Feedback" class="w-32 px-2 py-1.5 rounded-lg border border-slate-200 text-xs">
                                <button type="submit" class="px-3 py-1.5 rounded-lg bg-emerald-600 text-white text-xs font-bold">Simpan</button>
                            </form>
                        </td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection
