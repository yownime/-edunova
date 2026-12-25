<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Tagihan;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use Illuminate\Validation\Rules\Password;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'password' => ['required', 'confirmed', Password::min(6)],
            'role' => 'required|in:mahasiswa,dosen',
            'nim_nidn' => 'nullable|string|max:50',
            'prodi' => 'nullable|string|max:100',
            'fcm_token' => 'nullable|string',
        ]);

        $user = User::create([
            'name' => $validated['name'],
            'email' => $validated['email'],
            'password' => Hash::make($validated['password']),
            'role' => $validated['role'],
            'auth_provider' => 'email',
            'nim_nidn' => $validated['nim_nidn'] ?? null,
            'prodi' => $validated['prodi'] ?? 'Sistem Informasi',
            'fcm_token' => $validated['fcm_token'] ?? null,
        ]);

        $this->ensureDefaultTagihanForMahasiswa($user);

        $token = $user->createToken('edunova-token')->plainTextToken;

        return response()->json([
            'message' => 'Registrasi berhasil',
            'user' => $user,
            'token' => $token,
        ], 201);
    }

    public function login(Request $request)
    {
        $validated = $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
            'fcm_token' => 'nullable|string',
        ]);

        $user = User::where('email', $validated['email'])->first();

        if (!$user || !Hash::check($validated['password'], $user->password)) {
            return response()->json([
                'message' => 'Email atau password salah',
            ], 401);
        }

        if (!empty($validated['fcm_token'])) {
            $user->update(['fcm_token' => $validated['fcm_token']]);
        }

        $token = $user->createToken('edunova-token')->plainTextToken;

        return response()->json([
            'message' => 'Login berhasil',
            'user' => $user->fresh(),
            'token' => $token,
        ]);
    }

    public function firebaseSync(Request $request)
    {
        $validated = $request->validate([
            'firebase_uid' => 'required|string|max:128',
            'email' => 'required|email|max:255',
            'name' => 'nullable|string|max:255',
            'role' => 'required|in:mahasiswa,dosen',
            'auth_provider' => 'nullable|in:email,google',
            'fcm_token' => 'nullable|string',
            'avatar_url' => 'nullable|string|max:500',
            'nim_nidn' => 'nullable|string|max:50',
            'prodi' => 'nullable|string|max:100',
        ]);

        $user = User::where('firebase_uid', $validated['firebase_uid'])
            ->orWhere('email', $validated['email'])
            ->first();

        if ($user) {
            if ($user->role !== $validated['role'] && $user->role !== 'admin') {
                return response()->json([
                    'message' => $user->role === 'dosen'
                        ? 'Akun ini terdaftar sebagai Dosen. Silakan login di Aplikasi Dosen.'
                        : 'Akun ini terdaftar sebagai Mahasiswa. Silakan login di Aplikasi Mahasiswa.',
                ], 403);
            }

            $user->update([
                'firebase_uid' => $validated['firebase_uid'],
                'name' => !empty($validated['name']) ? $validated['name'] : $user->name,
                'auth_provider' => $validated['auth_provider'] ?? $user->auth_provider,
                'fcm_token' => !empty($validated['fcm_token']) ? $validated['fcm_token'] : $user->fcm_token,
                'avatar_url' => !empty($validated['avatar_url']) ? $validated['avatar_url'] : $user->avatar_url,
            ]);
        } else {
            $user = User::create([
                'firebase_uid' => $validated['firebase_uid'],
                'name' => !empty($validated['name'])
                    ? $validated['name']
                    : ucfirst(explode('@', $validated['email'])[0]),
                'email' => $validated['email'],
                'password' => Hash::make(Str::random(24)),
                'role' => $validated['role'],
                'auth_provider' => $validated['auth_provider'] ?? 'email',
                'nim_nidn' => $validated['nim_nidn'] ?? ($validated['role'] === 'mahasiswa'
                    ? '2204' . random_int(100000, 999999)
                    : '00' . random_int(10000000, 99999999)),
                'prodi' => $validated['prodi'] ?? 'Sistem Informasi',
                'fcm_token' => $validated['fcm_token'] ?? null,
                'avatar_url' => $validated['avatar_url'] ?? null,
            ]);
        }

        $this->ensureDefaultTagihanForMahasiswa($user);

        $token = $user->createToken('edunova-firebase')->plainTextToken;

        return response()->json([
            'message' => 'Sinkronisasi akun Firebase & MySQL berhasil',
            'user' => $user->fresh(),
            'token' => $token,
        ]);
    }

    public function updateProfile(Request $request)
    {
        $user = $request->user();

        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'nim_nidn' => 'nullable|string|max:50',
            'prodi' => 'nullable|string|max:100',
        ]);

        $user->update($validated);

        return response()->json([
            'message' => 'Profil berhasil diperbarui',
            'user' => $user->fresh(),
        ]);
    }

    public function saveFcmToken(Request $request)
    {
        $validated = $request->validate([
            'fcm_token' => 'required|string',
        ]);

        $request->user()->update([
            'fcm_token' => $validated['fcm_token'],
        ]);

        return response()->json([
            'message' => 'FCM token tersimpan',
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->json([
            'message' => 'Logout berhasil',
        ]);
    }

    private function ensureDefaultTagihanForMahasiswa(User $user): void
    {
        if ($user->role !== 'mahasiswa' || $user->tagihans()->exists()) {
            return;
        }

        Tagihan::create([
            'mahasiswa_id' => $user->id,
            'kode_tagihan' => 'UKT-2026-' . $user->id . '01',
            'judul' => 'UKT Semester 5 (2026/2027)',
            'deskripsi' => 'Uang Kuliah Tunggal Semester Ganjil Tahun Akademik 2026/2027.',
            'kategori' => 'ukt',
            'nominal' => 3500000,
            'jatuh_tempo' => now()->addDays(20)->toDateString(),
            'status' => 'belum_bayar',
        ]);

        Tagihan::create([
            'mahasiswa_id' => $user->id,
            'kode_tagihan' => 'LAB-2026-' . $user->id . '02',
            'judul' => 'Biaya Praktikum & Laboratorium',
            'deskripsi' => 'Biaya praktikum Basis Data, Pemrograman Web, dan Jaringan Komputer.',
            'kategori' => 'praktikum',
            'nominal' => 450000,
            'jatuh_tempo' => now()->addDays(14)->toDateString(),
            'status' => 'belum_bayar',
        ]);
    }
}
