<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('mata_kuliahs', 'kode_gabung')) {
            Schema::table('mata_kuliahs', function (Blueprint $table) {
                $table->string('kode_gabung', 12)->nullable()->after('kode_mata_kuliah');
            });

            $rows = DB::table('mata_kuliahs')->get();
            foreach ($rows as $row) {
                $base = strtoupper(preg_replace('/[^A-Za-z0-9]/', '', (string) $row->kode_mata_kuliah));
                $code = substr($base ?: 'KLS', 0, 4) . str_pad((string) $row->id, 2, '0', STR_PAD_LEFT);
                while (DB::table('mata_kuliahs')->where('kode_gabung', $code)->exists()) {
                    $code = strtoupper(Str::random(6));
                }
                DB::table('mata_kuliahs')->where('id', $row->id)->update(['kode_gabung' => $code]);
            }

            Schema::table('mata_kuliahs', function (Blueprint $table) {
                $table->unique('kode_gabung');
            });
        }

        if (!Schema::hasTable('kelas_mahasiswa')) {
            Schema::create('kelas_mahasiswa', function (Blueprint $table) {
                $table->id();
                $table->foreignId('mata_kuliah_id')->constrained('mata_kuliahs')->cascadeOnDelete();
                $table->foreignId('mahasiswa_id')->constrained('users')->cascadeOnDelete();
                $table->timestamp('joined_at')->useCurrent();
                $table->timestamps();

                $table->unique(['mata_kuliah_id', 'mahasiswa_id']);
            });

            // Auto-enroll demo mahasiswa yang sudah ada sebelumnya agar akun demo tetap punya kelas bawaan
            $demoEmails = ['siti.amelia@edunova.ac.id', 'budi.santoso@edunova.ac.id'];
            $demoMhsIds = DB::table('users')->whereIn('email', $demoEmails)->pluck('id');
            $courseIds = DB::table('mata_kuliahs')->pluck('id');

            foreach ($demoMhsIds as $mhsId) {
                foreach ($courseIds as $mkId) {
                    DB::table('kelas_mahasiswa')->insertOrIgnore([
                        'mata_kuliah_id' => $mkId,
                        'mahasiswa_id' => $mhsId,
                        'joined_at' => now(),
                        'created_at' => now(),
                        'updated_at' => now(),
                    ]);
                }
            }
        }

        if (!Schema::hasTable('file_uploads')) {
            Schema::create('file_uploads', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->nullable()->constrained('users')->nullOnDelete();
                $table->string('original_name');
                $table->string('mime_type')->default('application/octet-stream');
                $table->unsignedBigInteger('size')->default(0);
                $table->longText('content_b64');
                $table->timestamps();
            });
        }

        if (!Schema::hasTable('laporans')) {
            Schema::create('laporans', function (Blueprint $table) {
                $table->id();
                $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
                $table->string('judul');
                $table->string('kategori')->default('kendala');
                $table->text('pesan');
                $table->string('status')->default('baru');
                $table->text('balasan_admin')->nullable();
                $table->timestamp('replied_at')->nullable();
                $table->timestamps();
            });
        }

        // Bersihkan URL dummy lama edunova.ac.id agar diarahkan ke halaman baca materi bawaan server
        DB::table('materis')
            ->where('link_url', 'like', '%edunova.ac.id%')
            ->update(['link_url' => null]);
    }

    public function down(): void
    {
        Schema::dropIfExists('laporans');
        Schema::dropIfExists('file_uploads');
        Schema::dropIfExists('kelas_mahasiswa');
        if (Schema::hasColumn('mata_kuliahs', 'kode_gabung')) {
            Schema::table('mata_kuliahs', function (Blueprint $table) {
                $table->dropUnique(['kode_gabung']);
                $table->dropColumn('kode_gabung');
            });
        }
    }
};
