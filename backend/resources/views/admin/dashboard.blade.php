@extends('admin.layout')
@section('title', 'Dashboard Overview - Edunova Admin')

@section('content')
<div class="flex flex-wrap items-center justify-between gap-4 mb-8">
    <div>
        <h2 class="text-2xl font-extrabold text-slate-900">Dashboard Portal Akademik</h2>
        <p class="text-sm text-slate-500">Ringkasan data real-time dari MySQL, Firebase Auth/FCM, dan Midtrans.</p>
    </div>
    <div class="flex flex-wrap items-center gap-2 text-xs font-semibold">
        <span class="px-3 py-1.5 rounded-full bg-emerald-100 text-emerald-700">● MySQL Terhubung</span>
        <span class="px-3 py-1.5 rounded-full {{ $fcmConfigured ? 'bg-emerald-100 text-emerald-700' : 'bg-amber-100 text-amber-800' }}">
            ● FCM {{ $fcmConfigured ? 'Aktif' : 'In-App (Butuh Service Account JSON)' }} • {{ $activeFcmUsers }} device
        </span>
        <span class="px-3 py-1.5 rounded-full {{ $midtransConfigured ? 'bg-emerald-100 text-emerald-700' : 'bg-blue-100 text-blue-700' }}">
            ● Midtrans {{ $midtransConfigured ? 'Sandbox API Aktif' : 'Mode Simulasi Lokal' }}
        </span>
        <form method="POST" action="{{ route('admin.system.migrate') }}" onsubmit="return confirm('Jalankan migrate & sync seeder database?')">
            @csrf
            <button type="submit" class="px-3 py-1.5 rounded-full bg-slate-800 text-white hover:bg-slate-700 transition">
                ↻ Sync Migrate &amp; Seed
            </button>
        </form>
    </div>
</div>

<!-- KPI Grid -->
<div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5 mb-8">
    <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
        <p class="text-xs font-bold uppercase text-slate-400">Pengguna Terdaftar</p>
        <p class="text-3xl font-extrabold text-slate-900 mt-1">{{ $stats['total_users'] }}</p>
        <p class="text-xs text-slate-500 mt-1">{{ $stats['total_dosen'] }} Dosen • {{ $stats['total_mahasiswa'] }} Mahasiswa</p>
    </div>
    <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
        <p class="text-xs font-bold uppercase text-slate-400">Akademik</p>
        <p class="text-3xl font-extrabold text-blue-600 mt-1">{{ $stats['total_matkul'] }}</p>
        <p class="text-xs text-slate-500 mt-1">Matkul • {{ $stats['total_materi'] }} Materi • {{ $stats['total_tugas'] }} Tugas</p>
    </div>
    <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
        <p class="text-xs font-bold uppercase text-slate-400">Pengumpulan & Absensi</p>
        <p class="text-3xl font-extrabold text-indigo-600 mt-1">{{ $stats['total_pengumpulan'] }}</p>
        <p class="text-xs text-slate-500 mt-1">Pengumpulan • {{ $stats['total_absensi'] }} Sesi Absensi</p>
    </div>
    <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm">
        <p class="text-xs font-bold uppercase text-slate-400">Pemasukan Midtrans</p>
        <p class="text-2xl font-extrabold text-emerald-600 mt-1">Rp {{ number_format($stats['total_pemasukan'], 0, ',', '.') }}</p>
        <p class="text-xs text-slate-500 mt-1">{{ $stats['tagihan_lunas'] }} Lunas • {{ $stats['tagihan_belum'] }} Belum Lunas</p>
    </div>
</div>

<!-- Two Columns Recent Activity -->
<div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
    <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
        <div class="flex items-center justify-between mb-4">
            <h3 class="font-bold text-slate-900">Transaksi Midtrans Terbaru</h3>
            <a href="{{ route('admin.pembayaran') }}" class="text-xs font-bold text-blue-600 hover:underline">Kelola →</a>
        </div>
        <div class="space-y-3">
            @forelse($recentPayments as $pay)
                <div class="flex items-center justify-between p-3 rounded-xl bg-slate-50 border border-slate-100">
                    <div>
                        <p class="text-sm font-bold text-slate-800">{{ $pay->mahasiswa->name ?? '-' }}</p>
                        <p class="text-xs text-slate-500">{{ $pay->tagihan->judul ?? $pay->order_id }} • {{ $pay->order_id }}</p>
                    </div>
                    <div class="text-right">
                        <p class="text-sm font-bold text-slate-900">Rp {{ number_format($pay->gross_amount, 0, ',', '.') }}</p>
                        <span class="text-[11px] px-2 py-0.5 rounded-full font-semibold {{ in_array($pay->transaction_status, ['settlement','capture']) ? 'bg-emerald-100 text-emerald-700' : 'bg-amber-100 text-amber-700' }}">
                            {{ $pay->transaction_status }}
                        </span>
                    </div>
                </div>
            @empty
                <p class="text-sm text-slate-400 py-4 text-center">Belum ada transaksi Midtrans.</p>
            @endforelse
        </div>
    </div>

    <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
        <div class="flex items-center justify-between mb-4">
            <h3 class="font-bold text-slate-900">Pengumpulan Tugas Terbaru</h3>
            <a href="{{ route('admin.akademik') }}" class="text-xs font-bold text-blue-600 hover:underline">Kelola →</a>
        </div>
        <div class="space-y-3">
            @forelse($recentSubmissions as $sub)
                <div class="flex items-center justify-between p-3 rounded-xl bg-slate-50 border border-slate-100">
                    <div>
                        <p class="text-sm font-bold text-slate-800">{{ $sub->mahasiswa->name ?? '-' }}</p>
                        <p class="text-xs text-slate-500">{{ $sub->tugas->judul ?? '-' }} ({{ $sub->tugas->mataKuliah->nama_mata_kuliah ?? '-' }})</p>
                    </div>
                    <div class="text-right">
                        <span class="text-xs font-bold {{ $sub->nilai !== null ? 'text-emerald-600' : 'text-amber-600' }}">
                            {{ $sub->nilai !== null ? 'Nilai: ' . $sub->nilai : 'Menunggu Nilai' }}
                        </span>
                    </div>
                </div>
            @empty
                <p class="text-sm text-slate-400 py-4 text-center">Belum ada pengumpulan tugas.</p>
            @endforelse
        </div>
    </div>
</div>
@endsection
