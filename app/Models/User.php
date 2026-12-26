<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'firebase_uid',
        'name',
        'email',
        'password',
        'role',
        'auth_provider',
        'nim_nidn',
        'prodi',
        'fcm_token',
        'avatar_url',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
        ];
    }

    public function mataKuliahs()
    {
        return $this->hasMany(MataKuliah::class, 'dosen_id');
    }

    public function kelasDiikuti()
    {
        return $this->belongsToMany(MataKuliah::class, 'kelas_mahasiswa', 'mahasiswa_id', 'mata_kuliah_id')
            ->withPivot('joined_at')
            ->withTimestamps();
    }

    public function laporans()
    {
        return $this->hasMany(Laporan::class, 'user_id');
    }

    public function tagihans()
    {
        return $this->hasMany(Tagihan::class, 'mahasiswa_id');
    }

    public function pembayarans()
    {
        return $this->hasMany(Pembayaran::class, 'mahasiswa_id');
    }
}
