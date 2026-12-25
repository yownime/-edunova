<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Absensi extends Model
{
    protected $fillable = [
        'mata_kuliah_id',
        'dosen_id',
        'judul_sesi',
        'pertemuan',
        'tanggal',
        'status_sesi',
    ];

    public function mataKuliah()
    {
        return $this->belongsTo(MataKuliah::class, 'mata_kuliah_id');
    }

    public function dosen()
    {
        return $this->belongsTo(User::class, 'dosen_id');
    }

    public function details()
    {
        return $this->hasMany(AbsensiDetail::class, 'absensi_id');
    }
}
