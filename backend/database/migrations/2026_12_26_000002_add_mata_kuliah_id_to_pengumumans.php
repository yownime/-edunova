<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('pengumumans', 'mata_kuliah_id')) {
            Schema::table('pengumumans', function (Blueprint $table) {
                $table->foreignId('mata_kuliah_id')
                    ->nullable()
                    ->after('user_id')
                    ->constrained('mata_kuliahs')
                    ->cascadeOnDelete();
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('pengumumans', 'mata_kuliah_id')) {
            Schema::table('pengumumans', function (Blueprint $table) {
                $table->dropConstrainedForeignId('mata_kuliah_id');
            });
        }
    }
};
