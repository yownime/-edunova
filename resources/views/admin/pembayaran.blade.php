@extends('admin.layout')
@section('title', 'Tagihan & Midtrans - Edunova Admin')

@section('content')
<div class="flex flex-wrap items-center justify-between gap-4 mb-6">
    <div>
        <h2 class="text-2xl font-extrabold text-slate-900">Tagihan UKT & Pembayaran Midtrans</h2>
        <p class="text-sm text-slate-500">Buat tagihan kuliah, pantau transaksi Snap Midtrans, dan verifikasi status pembayaran otomatis.</p>
    </div>
    <span class="px-3 py-1.5 rounded-full text-xs font-bold {{ $midtransConfigured ? 'bg-emerald-100 text-emerald-700' : 'bg-blue-100 text-blue-700' }}">
        {{ $midtransConfigured ? 'Midtrans Sandbox Key Terpasang' : 'Mode Simulasi Sandbox (Isi MIDTRANS_SERVER_KEY di .env untuk key asli)' }}
    </span>
</div>

<div class="grid grid-cols-1 lg:grid-cols-3 gap-6 mb-8">
    <!-- Buat Tagihan -->
    <div class="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm h-fit">
        <h3 class="font-bold text-slate-900 mb-4">Buat Tagihan Mahasiswa</h3>
        <form method="POST" action="{{ route('admin.tagihan.store') }}" class="space-y-3">
            @csrf
            <select name="target_mahasiswa" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
                <option value="all">Semua Mahasiswa ({{ $mahasiswas->count() }})</option>
                @foreach($mahasiswas as $m)
                    <option value="{{ $m->id }}">{{ $m->name }} ({{ $m->nim_nidn ?? $m->email }})</option>
                @endforeach
            </select>
            <input type="text" name="judul" placeholder="Judul (mis. UKT Semester 6)" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <select name="kategori" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
                <option value="ukt">UKT / SPP</option>
                <option value="praktikum">Praktikum / Lab</option>
                <option value="sertifikasi">Sertifikasi</option>
            </select>
            <input type="number" name="nominal" value="3500000" min="1000" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <input type="date" name="jatuh_tempo" value="{{ now()->addDays(14)->toDateString() }}" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <textarea name="deskripsi" placeholder="Deskripsi tagihan" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm"></textarea>
            <button type="submit" class="w-full py-2.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white font-bold text-sm">Terbitkan Tagihan</button>
        </form>
    </div>

    <!-- Riwayat Transaksi Midtrans -->
    <div class="lg:col-span-2 bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
        <h3 class="font-bold text-slate-900 mb-4">Transaksi Midtrans ({{ $pembayarans->count() }})</h3>
        <div class="overflow-x-auto">
            <table class="w-full text-sm text-left">
                <thead class="bg-slate-50 text-xs uppercase text-slate-500">
                    <tr>
                        <th class="px-3 py-2.5">Order ID & Mahasiswa</th>
                        <th class="px-3 py-2.5">Tagihan & Nominal</th>
                        <th class="px-3 py-2.5">Status</th>
                        <th class="px-3 py-2.5 text-right">Aksi</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                    @forelse($pembayarans as $pay)
                        <tr>
                            <td class="px-3 py-3">
                                <p class="font-mono text-xs font-bold text-slate-900">{{ $pay->order_id }}</p>
                                <p class="text-xs text-slate-500">{{ $pay->mahasiswa->name ?? '-' }}</p>
                            </td>
                            <td class="px-3 py-3">
                                <p class="font-semibold text-slate-800">{{ $pay->tagihan->judul ?? '-' }}</p>
                                <p class="text-xs text-slate-500">Rp {{ number_format($pay->gross_amount, 0, ',', '.') }} • {{ $pay->payment_type ?? 'snap' }}</p>
                            </td>
                            <td class="px-3 py-3">
                                <span class="px-2.5 py-1 rounded-full text-xs font-bold {{ in_array($pay->transaction_status, ['settlement','capture']) ? 'bg-emerald-100 text-emerald-700' : 'bg-amber-100 text-amber-700' }}">
                                    {{ strtoupper($pay->transaction_status) }}
                                </span>
                            </td>
                            <td class="px-3 py-3 text-right">
                                @if(!in_array($pay->transaction_status, ['settlement','capture']))
                                    <form method="POST" action="{{ route('admin.pembayaran.konfirmasi', $pay->id) }}" class="inline">
                                        @csrf
                                        <button type="submit" class="px-3 py-1.5 rounded-lg bg-emerald-600 text-white text-xs font-bold hover:bg-emerald-700">
                                            {{ $midtransConfigured ? 'Sync Midtrans' : 'Set Lunas (Test)' }}
                                        </button>
                                    </form>
                                @else
                                    <span class="text-xs text-emerald-600 font-bold">✓ Selesai</span>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="4" class="py-6 text-center text-slate-400">Belum ada transaksi pembayaran Midtrans.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- Daftar Semua Tagihan -->
<div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
    <h3 class="font-bold text-slate-900 mb-4">Semua Tagihan Mahasiswa ({{ $tagihans->count() }})</h3>
    <div class="overflow-x-auto">
        <table class="w-full text-sm text-left">
            <thead class="bg-slate-50 text-xs uppercase text-slate-500">
                <tr>
                    <th class="px-4 py-2.5">Kode</th>
                    <th class="px-4 py-2.5">Mahasiswa</th>
                    <th class="px-4 py-2.5">Tagihan</th>
                    <th class="px-4 py-2.5">Nominal</th>
                    <th class="px-4 py-2.5">Status</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-100">
                @foreach($tagihans as $t)
                    <tr>
                        <td class="px-4 py-3 font-mono text-xs">{{ $t->kode_tagihan }}</td>
                        <td class="px-4 py-3 font-semibold">{{ $t->mahasiswa->name ?? '-' }}</td>
                        <td class="px-4 py-3">{{ $t->judul }} <span class="text-xs text-slate-400">({{ strtoupper($t->kategori) }})</span></td>
                        <td class="px-4 py-3 font-bold">Rp {{ number_format($t->nominal, 0, ',', '.') }}</td>
                        <td class="px-4 py-3">
                            <span class="px-2.5 py-0.5 rounded-full text-xs font-bold {{ $t->status === 'lunas' ? 'bg-emerald-100 text-emerald-700' : ($t->status === 'menunggu' ? 'bg-amber-100 text-amber-700' : 'bg-rose-100 text-rose-700') }}">
                                {{ strtoupper(str_replace('_', ' ', $t->status)) }}
                            </span>
                        </td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection
