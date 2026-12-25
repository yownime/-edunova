@extends('admin.layout')
@section('title', 'Push Notification FCM - Edunova Admin')

@section('content')
<div class="flex flex-wrap items-center justify-between gap-4 mb-6">
    <div>
        <h2 class="text-2xl font-extrabold text-slate-900">Push Notification Center (Firebase FCM)</h2>
        <p class="text-sm text-slate-500">Kirim notifikasi real-time ke Aplikasi Dosen & Aplikasi Mahasiswa.</p>
    </div>
    <span class="px-3 py-1.5 rounded-full text-xs font-bold {{ $fcmConfigured ? 'bg-emerald-100 text-emerald-700' : 'bg-amber-100 text-amber-800' }}">
        {{ $fcmConfigured ? 'FCM Service Account Siap' : 'Taruh storage/app/firebase-service-account.json untuk FCM Push' }} • {{ $activeTokens }} device terdaftar
    </span>
</div>

<div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
    <div class="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm h-fit">
        <h3 class="font-bold text-slate-900 mb-4">Kirim Broadcast Notifikasi</h3>
        <form method="POST" action="{{ route('admin.notifikasi.send') }}" class="space-y-3">
            @csrf
            <select name="target_role" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
                <option value="semua">Semua (Dosen & Mahasiswa)</option>
                <option value="mahasiswa">Mahasiswa Saja</option>
                <option value="dosen">Dosen Saja</option>
            </select>
            <select name="tipe" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
                <option value="umum">Umum</option>
                <option value="akademik">Akademik</option>
                <option value="pengumuman">Pengumuman</option>
                <option value="pembayaran">Pembayaran UKT</option>
            </select>
            <input type="text" name="judul" placeholder="Judul Notifikasi" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <textarea name="pesan" rows="4" placeholder="Isi pesan push notification..." required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm"></textarea>
            <button type="submit" class="w-full py-2.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white font-bold text-sm">Kirim Notifikasi</button>
        </form>
    </div>

    <div class="lg:col-span-2 bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
        <h3 class="font-bold text-slate-900 mb-4">Riwayat Notifikasi ({{ $notifikasis->count() }})</h3>
        <div class="space-y-3">
            @foreach($notifikasis as $n)
                <div class="p-4 rounded-xl bg-slate-50 border border-slate-100 flex items-start justify-between gap-4">
                    <div>
                        <div class="flex items-center gap-2 mb-1">
                            <span class="px-2 py-0.5 rounded-full text-[11px] font-bold bg-blue-100 text-blue-700">{{ strtoupper($n->target_role) }}</span>
                            <span class="px-2 py-0.5 rounded-full text-[11px] font-semibold bg-slate-200 text-slate-700">{{ $n->tipe }}</span>
                        </div>
                        <p class="font-bold text-slate-900 text-sm">{{ $n->judul }}</p>
                        <p class="text-xs text-slate-600 mt-0.5">{{ $n->pesan }}</p>
                    </div>
                    <div class="text-right shrink-0">
                        <span class="text-[11px] font-bold {{ $n->fcm_sent ? 'text-emerald-600' : 'text-slate-400' }}">
                            {{ $n->fcm_sent ? '✓ FCM Sent' : 'In-App DB' }}
                        </span>
                        <p class="text-[11px] text-slate-400 mt-1">{{ $n->created_at?->diffForHumans() }}</p>
                    </div>
                </div>
            @endforeach
        </div>
    </div>
</div>
@endsection
