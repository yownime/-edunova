<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pengumuman extends Model
{
    protected $table = 'pengumumans';

    protected $fillable = [
        'user_id',
        'judul',
        'isi',
        'kategori',
        'target_role',
    ];

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
