@extends('admin.layout')
@section('title', 'Laporan & Bantuan - Edunova Admin')

@section('content')
<div class="mb-6">
    <h2 class="text-2xl font-extrabold text-slate-900">Laporan & Pesan Bantuan Pengguna</h2>
    <p class="text-sm text-slate-500">Semua kendala dan pesan dari Dosen maupun Mahasiswa masuk ke halaman ini dan dapat dibalas langsung beserta notifikasi aplikasi.</p>
</div>

<div class="grid grid-cols-1 md:grid-cols-3 gap-4 mb-8">
    <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
        <p class="text-xs font-bold uppercase tracking-wider text-amber-600">Laporan Baru</p>
        <p class="text-3xl font-extrabold text-slate-900 mt-1">{{ $baruCount }}</p>
    </div>
    <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
        <p class="text-xs font-bold uppercase tracking-wider text-blue-600">Sedang Diproses</p>
        <p class="text-3xl font-extrabold text-slate-900 mt-1">{{ $diprosesCount }}</p>
    </div>
    <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
        <p class="text-xs font-bold uppercase tracking-wider text-emerald-600">Selesai</p>
        <p class="text-3xl font-extrabold text-slate-900 mt-1">{{ $selesaiCount }}</p>
    </div>
</div>

<div class="space-y-4">
    @forelse($laporans as $item)
        @php
            $badgeClass = match($item->status) {
                'selesai' => 'bg-emerald-100 text-emerald-700',
                'diproses' => 'bg-blue-100 text-blue-700',
                default => 'bg-amber-100 text-amber-700',
            };
        @endphp
        <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
            <div class="flex flex-wrap items-start justify-between gap-4 mb-4">
                <div>
                    <div class="flex flex-wrap items-center gap-2 mb-1.5">
                        <span class="px-2.5 py-0.5 rounded-full text-xs font-bold uppercase {{ $badgeClass }}">
                            {{ $item->status }}
                        </span>
                        <span class="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-slate-100 text-slate-600 uppercase">
                            {{ $item->kategori }}
                        </span>
                        <span class="text-xs text-slate-400">
                            {{ $item->created_at?->format('d M Y, H:i') }}
                        </span>
                    </div>
                    <h3 class="text-lg font-bold text-slate-900">{{ $item->judul }}</h3>
                    <p class="text-xs text-slate-500 mt-0.5">
                        Pengirim: <span class="font-semibold text-slate-700">{{ $item->user->name ?? 'Pengguna' }}</span>
                        ({{ strtoupper($item->user->role ?? '-') }} • {{ $item->user->email ?? '-' }})
                    </p>
                </div>
            </div>

            <div class="p-4 rounded-xl bg-slate-50 border border-slate-100 text-sm text-slate-700 whitespace-pre-line mb-4">{{ $item->pesan }}</div>

            @if($item->balasan_admin)
                <div class="p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-sm text-emerald-900 mb-4">
                    <p class="text-xs font-bold uppercase text-emerald-700 mb-1">
                        Balasan Admin ({{ $item->replied_at?->format('d M Y, H:i') ?? '-' }})
                    </p>
                    <p class="whitespace-pre-line">{{ $item->balasan_admin }}</p>
                </div>
            @endif

            <form method="POST" action="{{ route('admin.reports.reply', $item->id) }}" class="grid grid-cols-1 md:grid-cols-4 gap-3 items-start">
                @csrf
                <select name="status" class="px-3 py-2 rounded-xl border border-slate-200 text-sm">
                    <option value="diproses" @selected($item->status === 'diproses' || $item->status === 'baru')>Diproses</option>
                    <option value="selesai" @selected($item->status === 'selesai')>Selesai</option>
                    <option value="baru" @selected($item->status === 'baru')>Baru</option>
                </select>
                <input
                    type="text"
                    name="balasan_admin"
                    value="{{ old('balasan_admin', $item->balasan_admin) }}"
                    placeholder="Tulis balasan untuk pengguna..."
                    required
                    class="md:col-span-2 px-3 py-2 rounded-xl border border-slate-200 text-sm"
                >
                <button type="submit" class="py-2 px-4 rounded-xl bg-blue-600 hover:bg-blue-700 text-white text-sm font-bold transition">
                    Kirim Balasan
                </button>
            </form>
        </div>
    @empty
        <div class="bg-white rounded-2xl border border-slate-200 p-10 text-center text-slate-500">
            Belum ada laporan atau pesan bantuan dari pengguna.
        </div>
    @endforelse
</div>
@endsection
