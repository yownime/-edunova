@extends('admin.layout')
@section('title', 'Manajemen Users - Edunova Admin')

@section('content')
<div class="mb-6">
    <h2 class="text-2xl font-extrabold text-slate-900">Manajemen Users (MySQL & Firebase)</h2>
    <p class="text-sm text-slate-500">Daftar user dari database MySQL termasuk akun yang daftar via Email maupun Google Sign-In.</p>
</div>

<div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
    <!-- Form Tambah User -->
    <div class="bg-white p-6 rounded-2xl border border-slate-200 shadow-sm h-fit">
        <h3 class="font-bold text-slate-900 mb-4">Tambah User Baru</h3>
        <form method="POST" action="{{ route('admin.users.store') }}" class="space-y-3">
            @csrf
            <input type="text" name="name" placeholder="Nama Lengkap" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <input type="email" name="email" placeholder="Email" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <input type="password" name="password" placeholder="Password (min 6)" required class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <select name="role" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
                <option value="mahasiswa">Mahasiswa</option>
                <option value="dosen">Dosen</option>
                <option value="admin">Admin</option>
            </select>
            <input type="text" name="nim_nidn" placeholder="NIM / NIDN" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <input type="text" name="prodi" placeholder="Program Studi (mis. Sistem Informasi)" class="w-full px-3.5 py-2.5 rounded-xl border border-slate-200 text-sm">
            <button type="submit" class="w-full py-2.5 rounded-xl bg-blue-600 hover:bg-blue-700 text-white font-bold text-sm">Simpan User</button>
        </form>
    </div>

    <!-- Tabel Users -->
    <div class="lg:col-span-2 bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
        <div class="overflow-x-auto">
            <table class="w-full text-sm text-left">
                <thead class="bg-slate-50 text-xs uppercase text-slate-500 border-b border-slate-200">
                    <tr>
                        <th class="px-4 py-3">Nama & Email</th>
                        <th class="px-4 py-3">Role & NIM/NIDN</th>
                        <th class="px-4 py-3">Auth / FCM</th>
                        <th class="px-4 py-3 text-right">Aksi</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                    @foreach($users as $u)
                        <tr class="hover:bg-slate-50">
                            <td class="px-4 py-3">
                                <p class="font-bold text-slate-900">{{ $u->name }}</p>
                                <p class="text-xs text-slate-500">{{ $u->email }}</p>
                            </td>
                            <td class="px-4 py-3">
                                <span class="px-2 py-0.5 rounded-full text-xs font-bold {{ $u->role === 'admin' ? 'bg-purple-100 text-purple-700' : ($u->role === 'dosen' ? 'bg-blue-100 text-blue-700' : 'bg-emerald-100 text-emerald-700') }}">
                                    {{ strtoupper($u->role) }}
                                </span>
                                <p class="text-xs text-slate-500 mt-1">{{ $u->nim_nidn ?? '-' }} • {{ $u->prodi ?? '-' }}</p>
                            </td>
                            <td class="px-4 py-3 text-xs">
                                <p class="font-semibold text-slate-700">Provider: {{ $u->auth_provider }}</p>
                                <p class="{{ $u->fcm_token ? 'text-emerald-600' : 'text-slate-400' }}">
                                    {{ $u->fcm_token ? '✓ FCM Token Aktif' : 'Belum ada token' }}
                                </p>
                            </td>
                            <td class="px-4 py-3 text-right">
                                @if($u->id !== auth()->id())
                                    <form method="POST" action="{{ route('admin.users.delete', $u->id) }}" onsubmit="return confirm('Hapus user ini?')">
                                        @csrf @method('DELETE')
                                        <button type="submit" class="px-3 py-1 rounded-lg bg-rose-50 text-rose-600 hover:bg-rose-600 hover:text-white text-xs font-bold">Hapus</button>
                                    </form>
                                @endif
                            </td>
                        </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection
