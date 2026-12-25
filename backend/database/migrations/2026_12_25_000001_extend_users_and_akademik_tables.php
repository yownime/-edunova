<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            if (!Schema::hasColumn('users', 'firebase_uid')) {
                $table->string('firebase_uid')->nullable()->unique()->after('id');
            }
            if (!Schema::hasColumn('users', 'auth_provider')) {
                $table->string('auth_provider')->default('email')->after('role');
            }
            if (!Schema::hasColumn('users', 'nim_nidn')) {
                $table->string('nim_nidn')->nullable()->after('auth_provider');
            }
            if (!Schema::hasColumn('users', 'prodi')) {
                $table->string('prodi')->nullable()->after('nim_nidn');
            }
            if (!Schema::hasColumn('users', 'fcm_token')) {
                $table->text('fcm_token')->nullable()->after('prodi');
            }
            if (!Schema::hasColumn('users', 'avatar_url')) {
                $table->string('avatar_url')->nullable()->after('fcm_token');
            }
        });

        Schema::table('mata_kuliahs', function (Blueprint $table) {
            if (!Schema::hasColumn('mata_kuliahs', 'sks')) {
                $table->unsignedTinyInteger('sks')->default(3)->after('deskripsi');
            }
            if (!Schema::hasColumn('mata_kuliahs', 'hari')) {
                $table->string('hari')->nullable()->after('sks');
            }
            if (!Schema::hasColumn('mata_kuliahs', 'jam')) {
                $table->string('jam')->nullable()->after('hari');
            }
            if (!Schema::hasColumn('mata_kuliahs', 'ruangan')) {
                $table->string('ruangan')->nullable()->after('jam');
            }
            if (!Schema::hasColumn('mata_kuliahs', 'semester')) {
                $table->unsignedTinyInteger('semester')->default(5)->after('ruangan');
            }
        });

        Schema::table('tugas', function (Blueprint $table) {
            if (!Schema::hasColumn('tugas', 'file_lampiran')) {
                $table->string('file_lampiran')->nullable()->after('deadline');
            }
            if (!Schema::hasColumn('tugas', 'status')) {
                $table->string('status')->default('aktif')->after('file_lampiran');
            }
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn([
                'firebase_uid',
                'auth_provider',
                'nim_nidn',
                'prodi',
                'fcm_token',
                'avatar_url',
            ]);
        });

        Schema::table('mata_kuliahs', function (Blueprint $table) {
            $table->dropColumn(['sks', 'hari', 'jam', 'ruangan', 'semester']);
        });

        Schema::table('tugas', function (Blueprint $table) {
            $table->dropColumn(['file_lampiran', 'status']);
        });
    }
};
