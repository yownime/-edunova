<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@edunova.ac.id'],
            [
                'name' => 'Admin Edunova',
                'password' => Hash::make('password123'),
                'role' => 'admin',
                'auth_provider' => 'email',
                'nim_nidn' => 'ADM001',
                'prodi' => 'Administrasi Akademik',
            ]
        );
    }
}
