<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Notifikasi extends Model
{
    protected $fillable = [
        'user_id',
        'target_role',
        'judul',
        'pesan',
        'tipe',
        'data_id',
        'is_read',
        'fcm_sent',
    ];

    protected function casts(): array
    {
        return [
            'is_read' => 'boolean',
            'fcm_sent' => 'boolean',
        ];
    }

    public function user()
    {
        return $this->belongsTo(User::class, 'user_id');
    }
}
