<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class FileUpload extends Model
{
    protected $fillable = [
        'user_id',
        'original_name',
        'mime_type',
        'size',
        'content_b64',
    ];

    protected $hidden = [
        'content_b64',
    ];
}
