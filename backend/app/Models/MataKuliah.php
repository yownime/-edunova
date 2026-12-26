<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class MataKuliah extends Model
{
    protected $table = 'mata_kuliahs';

    protected $fillable = [
        'nama_mata_kuliah',
        'kode_mata_kuliah',
        'kode_gabung',
        'deskripsi',
        'sks',
        'hari',
        'jam',
        'ruangan',
        'semester',
        'dosen_id',
    ];

    public function dosen()
    {
        return $this->belongsTo(User::class, 'dosen_id');
    }

    public function mahasiswas()
    {
        return $this->belongsToMany(User::class, 'kelas_mahasiswa', 'mata_kuliah_id', 'mahasiswa_id')
            ->withPivot('joined_at')
            ->withTimestamps();
    }

    public function materis()
    {
        return $this->hasMany(Materi::class, 'mata_kuliah_id');
    }

    public function tugas()
    {
        return $this->hasMany(Tugas::class, 'mata_kuliah_id');
    }

    public function absensis()
    {
        return $this->hasMany(Absensi::class, 'mata_kuliah_id');
    }
}
